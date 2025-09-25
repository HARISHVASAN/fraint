import { Request, Response } from 'express';
import { RazorpayService } from '../services/razorpayService';
import { ApiResponse, RazorpayOrderRequest } from '../types';

export class PaymentController {
  private razorpayService: RazorpayService;

  constructor() {
    this.razorpayService = new RazorpayService();
  }

  async createOrder(req: Request, res: Response): Promise<void> {
    try {
      const { amount, currency = 'INR', receipt, notes } = req.body as RazorpayOrderRequest;

      // Validate required fields
      if (!amount || !receipt) {
        res.status(400).json({
          success: false,
          error: 'Missing required fields',
          message: 'Amount and receipt are required',
        });
        return;
      }

      // Validate amount
      if (amount < 1 || amount > 100000) {
        res.status(400).json({
          success: false,
          error: 'Invalid amount',
          message: 'Amount must be between 1 and 100000',
        });
        return;
      }

      const orderData: RazorpayOrderRequest = {
        amount,
        currency,
        receipt,
        notes,
      };

      const order = await this.razorpayService.createOrder(orderData);

      const response: ApiResponse = {
        success: true,
        data: order,
        message: 'Order created successfully',
      };

      res.status(201).json(response);
    } catch (error) {
      console.error('Error creating order:', error);
      res.status(500).json({
        success: false,
        error: 'Internal server error',
        message: 'Failed to create order',
      });
    }
  }

  async handleWebhook(req: Request, res: Response): Promise<void> {
    try {
      const signature = req.headers['x-razorpay-signature'] as string;
      const body = JSON.stringify(req.body);

      if (!signature) {
        res.status(400).json({
          success: false,
          error: 'Missing signature',
          message: 'Razorpay signature is required',
        });
        return;
      }

      // Verify webhook signature
      const isValid = this.razorpayService.verifyWebhookSignature(
        body,
        signature,
        process.env.RAZORPAY_WEBHOOK_SECRET!
      );

      if (!isValid) {
        res.status(400).json({
          success: false,
          error: 'Invalid signature',
          message: 'Webhook signature verification failed',
        });
        return;
      }

      const webhookData = req.body;
      
      // Handle different webhook events
      switch (webhookData.event) {
        case 'payment.captured':
          await this.handlePaymentCaptured(webhookData);
          break;
        case 'payment.failed':
          await this.handlePaymentFailed(webhookData);
          break;
        case 'order.paid':
          await this.handleOrderPaid(webhookData);
          break;
        default:
          console.log(`Unhandled webhook event: ${webhookData.event}`);
      }

      res.status(200).json({
        success: true,
        message: 'Webhook processed successfully',
      });
    } catch (error) {
      console.error('Error processing webhook:', error);
      res.status(500).json({
        success: false,
        error: 'Internal server error',
        message: 'Failed to process webhook',
      });
    }
  }

  private async handlePaymentCaptured(webhookData: any): Promise<void> {
    try {
      const payment = webhookData.payload.payment.entity;
      const order = webhookData.payload.order.entity;

      console.log(`Payment captured: ${payment.id} for order: ${order.id}`);

      // Update payment status in database
      // You'll need to implement this based on your database schema
      // await updatePaymentStatus(payment.id, 'completed');

      // Send notification to user
      // await sendPaymentSuccessNotification(payment.id);
    } catch (error) {
      console.error('Error handling payment captured:', error);
    }
  }

  private async handlePaymentFailed(webhookData: any): Promise<void> {
    try {
      const payment = webhookData.payload.payment.entity;
      const order = webhookData.payload.order.entity;

      console.log(`Payment failed: ${payment.id} for order: ${order.id}`);

      // Update payment status in database
      // await updatePaymentStatus(payment.id, 'failed');

      // Send notification to user
      // await sendPaymentFailedNotification(payment.id);
    } catch (error) {
      console.error('Error handling payment failed:', error);
    }
  }

  private async handleOrderPaid(webhookData: any): Promise<void> {
    try {
      const order = webhookData.payload.order.entity;

      console.log(`Order paid: ${order.id}`);

      // Update order status in database
      // await updateOrderStatus(order.id, 'paid');

      // Trigger any post-payment actions
      // await handlePostPaymentActions(order.id);
    } catch (error) {
      console.error('Error handling order paid:', error);
    }
  }
}
