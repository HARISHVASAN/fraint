# Use Node.js 18 Alpine as base image
FROM node:18-alpine

# Install Python and required packages for the timetable solver
RUN apk add --no-cache python3 py3-pip

# Install Python dependencies for OR-Tools
RUN pip3 install ortools

# Set working directory
WORKDIR /app

# Copy package files
COPY package.json pnpm-lock.yaml ./

# Install pnpm
RUN npm install -g pnpm

# Install dependencies
RUN pnpm install

# Copy source code
COPY . .

# Build the application
RUN pnpm build

# Expose port
EXPOSE 3000

# Set environment variables
ENV NODE_ENV=production
ENV PORT=3000

# Start the application
CMD ["pnpm", "start"]


