import * as Sentry from '@sentry/node';
import { config } from '../config';
import { logger } from './logger';

export const initializeSentry = (): void => {
  if (!config.sentry?.dsn) {
    logger.warn('Sentry DSN not configured, error tracking disabled');
    return;
  }

  Sentry.init({
    dsn: config.sentry.dsn,
    environment: config.environment,
    tracesSampleRate: config.environment === 'production' ? 0.1 : 1.0,
    profilesSampleRate: config.environment === 'production' ? 0.1 : 1.0,
    integrations: [
      // Enable HTTP calls tracing
      new Sentry.Integrations.Http({ tracing: true }),
      // Enable Express.js tracing
      new Sentry.Integrations.Express({ app: require('../index').app }),
    ],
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

  logger.info('Sentry initialized successfully');
};

export const captureException = (error: Error, context?: any): void => {
  logger.error('Capturing exception:', error);
  Sentry.captureException(error, {
    extra: context,
  });
};

export const captureMessage = (message: string, level: Sentry.SeverityLevel = 'info'): void => {
  logger.info('Capturing message:', message);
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

