import * as Sentry from '@sentry/react-native';
import { config } from '@miles2smiles/shared';

export const initializeSentry = (): void => {
  if (!config.sentry?.dsn) {
    console.warn('Sentry DSN not configured, error tracking disabled');
    return;
  }

  Sentry.init({
    dsn: config.sentry.dsn,
    environment: config.environment,
    tracesSampleRate: config.environment === 'production' ? 0.1 : 1.0,
    beforeSend(event) {
      // Filter out sensitive data
      if (event.request?.data) {
        delete event.request.data.password;
        delete event.request.data.token;
        delete event.request.data.secret;
      }
      return event;
    },
  });

  console.log('Sentry initialized successfully');
};

export const captureException = (error: Error, context?: any): void => {
  console.error('Capturing exception:', error);
  Sentry.captureException(error, {
    extra: context,
  });
};

export const captureMessage = (message: string, level: Sentry.SeverityLevel = 'info'): void => {
  console.log('Capturing message:', message);
  Sentry.captureMessage(message, level);
};

export const setUserContext = (user: any): void => {
  Sentry.setUser({
    id: user.id,
    email: user.email,
    phone: user.phone,
    role: user.role,
  });
};

export const addBreadcrumb = (message: string, category: string = 'custom', data?: any): void => {
  Sentry.addBreadcrumb({
    message,
    category,
    data,
    level: 'info',
  });
};

export const setTag = (key: string, value: string): void => {
  Sentry.setTag(key, value);
};

export const setContext = (key: string, context: any): void => {
  Sentry.setContext(key, context);
};

