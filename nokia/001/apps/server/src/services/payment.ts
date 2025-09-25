import Razorpay from 'razorpay';
import { config } from '../config';
import { logger } from '../utils/logger';
import { Transaction, PaymentMethod, PaymentStatus } from '@miles2smiles/shared';
import crypto from 'crypto';

export class PaymentService {
  private razorpay: Razorpay;

  constructor() {
    this.razorpay = new Razorpay({
      key_id: config.razorpay.keyId,
      key_secret: config.razorpay.keySecret,
    });
  }

  /**
   * Create a new payment order
   */
  async createOrder(
    amount: number,
    currency: string = 'INR',
    receipt: string,
    notes?: Record<string, any>
  ): Promise<any> {
    try {
      const options = {
        amount: Math.round(amount * 100), // Convert to paise
        currency,
        receipt,
        notes: notes || {},
        payment_capture: 1, // Auto capture payment
      };

      const order = await this.razorpay.orders.create(options);
      logger.info('Payment order created:', { orderId: order.id, amount });
      
      return order;
    } catch (error) {
      logger.error('Error creating payment order:', error);
      throw new Error('Failed to create payment order');
    }
  }

  /**
   * Verify payment signature
   */
  verifyPaymentSignature(
    razorpayOrderId: string,
    razorpayPaymentId: string,
    razorpaySignature: string
  ): boolean {
    try {
      const body = razorpayOrderId + '|' + razorpayPaymentId;
      const expectedSignature = crypto
        .createHmac('sha256', config.razorpay.keySecret)
        .update(body)
        .digest('hex');

      const isValid = expectedSignature === razorpaySignature;
      
      if (isValid) {
        logger.info('Payment signature verified successfully');
      } else {
        logger.warn('Payment signature verification failed');
      }

      return isValid;
    } catch (error) {
      logger.error('Error verifying payment signature:', error);
      return false;
    }
  }

  /**
   * Capture payment
   */
  async capturePayment(
    paymentId: string,
    amount: number,
    currency: string = 'INR'
  ): Promise<any> {
    try {
      const capture = await this.razorpay.payments.capture(
        paymentId,
        Math.round(amount * 100), // Convert to paise
        currency
      );

      logger.info('Payment captured successfully:', { paymentId, amount });
      return capture;
    } catch (error) {
      logger.error('Error capturing payment:', error);
      throw new Error('Failed to capture payment');
    }
  }

  /**
   * Refund payment
   */
  async refundPayment(
    paymentId: string,
    amount?: number,
    notes?: string
  ): Promise<any> {
    try {
      const refundOptions: any = {
        payment_id: paymentId,
      };

      if (amount) {
        refundOptions.amount = Math.round(amount * 100); // Convert to paise
      }

      if (notes) {
        refundOptions.notes = { reason: notes };
      }

      const refund = await this.razorpay.payments.refund(paymentId, refundOptions);
      
      logger.info('Payment refunded successfully:', { paymentId, refundId: refund.id });
      return refund;
    } catch (error) {
      logger.error('Error refunding payment:', error);
      throw new Error('Failed to refund payment');
    }
  }

  /**
   * Get payment details
   */
  async getPaymentDetails(paymentId: string): Promise<any> {
    try {
      const payment = await this.razorpay.payments.fetch(paymentId);
      return payment;
    } catch (error) {
      logger.error('Error fetching payment details:', error);
      throw new Error('Failed to fetch payment details');
    }
  }

  /**
   * Get order details
   */
  async getOrderDetails(orderId: string): Promise<any> {
    try {
      const order = await this.razorpay.orders.fetch(orderId);
      return order;
    } catch (error) {
      logger.error('Error fetching order details:', error);
      throw new Error('Failed to fetch order details');
    }
  }

  /**
   * Create a wallet transaction
   */
  async createWalletTransaction(
    userId: string,
    amount: number,
    type: 'credit' | 'debit',
    description: string,
    rideId?: string
  ): Promise<Transaction> {
    try {
      // This would typically interact with your database
      // For now, we'll return a mock transaction
      const transaction: Transaction = {
        id: crypto.randomUUID(),
        userId,
        rideId,
        amount: type === 'credit' ? amount : -amount,
        currency: 'INR',
        paymentMethod: 'wallet' as PaymentMethod,
        status: 'completed' as PaymentStatus,
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString(),
      };

      logger.info('Wallet transaction created:', { userId, amount, type });
      return transaction;
    } catch (error) {
      logger.error('Error creating wallet transaction:', error);
      throw new Error('Failed to create wallet transaction');
    }
  }

  /**
   * Process ride payment
   */
  async processRidePayment(
    rideId: string,
    amount: number,
    paymentMethod: PaymentMethod,
    paymentDetails?: any
  ): Promise<Transaction> {
    try {
      let transaction: Transaction;

      switch (paymentMethod) {
        case 'card':
        case 'upi':
        case 'netbanking':
          // Create Razorpay order for online payments
          const order = await this.createOrder(
            amount,
            'INR',
            `ride_${rideId}`,
            { rideId, paymentMethod }
          );
          
          transaction = {
            id: crypto.randomUUID(),
            userId: '', // This would come from the ride data
            rideId,
            amount,
            currency: 'INR',
            paymentMethod,
            status: 'pending' as PaymentStatus,
            gatewayTransactionId: order.id,
            gatewayResponse: order,
            createdAt: new Date().toISOString(),
            updatedAt: new Date().toISOString(),
          };
          break;

        case 'wallet':
          // Process wallet payment
          transaction = await this.createWalletTransaction(
            '', // This would come from the ride data
            amount,
            'debit',
            `Payment for ride ${rideId}`,
            rideId
          );
          break;

        case 'cash':
          // Cash payment - mark as pending until driver confirms
          transaction = {
            id: crypto.randomUUID(),
            userId: '', // This would come from the ride data
            rideId,
            amount,
            currency: 'INR',
            paymentMethod,
            status: 'pending' as PaymentStatus,
            createdAt: new Date().toISOString(),
            updatedAt: new Date().toISOString(),
          };
          break;

        default:
          throw new Error(`Unsupported payment method: ${paymentMethod}`);
      }

      logger.info('Ride payment processed:', { rideId, amount, paymentMethod });
      return transaction;
    } catch (error) {
      logger.error('Error processing ride payment:', error);
      throw new Error('Failed to process ride payment');
    }
  }

  /**
   * Handle webhook events
   */
  async handleWebhook(event: string, data: any): Promise<void> {
    try {
      logger.info('Processing webhook event:', { event, data });

      switch (event) {
        case 'payment.captured':
          await this.handlePaymentCaptured(data);
          break;
        case 'payment.failed':
          await this.handlePaymentFailed(data);
          break;
        case 'refund.created':
          await this.handleRefundCreated(data);
          break;
        default:
          logger.warn('Unhandled webhook event:', event);
      }
    } catch (error) {
      logger.error('Error handling webhook:', error);
      throw error;
    }
  }

  private async handlePaymentCaptured(data: any): Promise<void> {
    // Update transaction status in database
    logger.info('Payment captured:', data);
    // Implementation would update the database
  }

  private async handlePaymentFailed(data: any): Promise<void> {
    // Update transaction status in database
    logger.info('Payment failed:', data);
    // Implementation would update the database
  }

  private async handleRefundCreated(data: any): Promise<void> {
    // Update transaction status in database
    logger.info('Refund created:', data);
    // Implementation would update the database
  }

  /**
   * Calculate commission for driver
   */
  calculateDriverCommission(amount: number): number {
    const commissionPercentage = config.constants.PAYMENT_CONFIG.COMMISSION_PERCENTAGE;
    return Math.round(amount * (commissionPercentage / 100));
  }

  /**
   * Calculate driver payout
   */
  calculateDriverPayout(amount: number): number {
    const commission = this.calculateDriverCommission(amount);
    return amount - commission;
  }
}

export const paymentService = new PaymentService();

