import { Router } from 'express';
import { PaymentController } from '../controllers/paymentController';

const router = Router();
const paymentController = new PaymentController();

// Create Razorpay order
router.post('/order', paymentController.createOrder.bind(paymentController));

// Handle Razorpay webhooks
router.post('/webhook', paymentController.handleWebhook.bind(paymentController));

export default router;
