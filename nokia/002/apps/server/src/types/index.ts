export interface RazorpayOrderRequest {
  amount: number;
  currency: string;
  receipt: string;
  notes?: Record<string, string>;
}

export interface RazorpayOrderResponse {
  id: string;
  amount: number;
  currency: string;
  receipt: string;
  status: string;
  created_at: number;
}

export interface RazorpayWebhookPayload {
  event: string;
  created_at: number;
  payload: {
    payment: {
      entity: {
        id: string;
        amount: number;
        currency: string;
        status: string;
        order_id: string;
        method: string;
        created_at: number;
      };
    };
    order: {
      entity: {
        id: string;
        amount: number;
        currency: string;
        status: string;
        receipt: string;
        created_at: number;
      };
    };
  };
}

export interface NotificationRequest {
  userId: string;
  title: string;
  body: string;
  type: 'trip_match' | 'pickup_soon' | 'payment_success' | 'general';
  data?: Record<string, any>;
}

export interface FCMNotification {
  token: string;
  notification: {
    title: string;
    body: string;
  };
  data?: Record<string, string>;
}

export interface ApiResponse<T = any> {
  success: boolean;
  data?: T;
  error?: string;
  message?: string;
}

export interface ErrorResponse {
  success: false;
  error: string;
  message: string;
  statusCode: number;
}
