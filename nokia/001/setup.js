const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

console.log('🚀 Setting up Miles2Smiles...\n');

// Check if we're in the right directory
if (!fs.existsSync('package.json')) {
  console.error('❌ Please run this script from the root directory');
  process.exit(1);
}

try {
  console.log('📦 Installing root dependencies...');
  execSync('npm install --no-optional', { stdio: 'inherit' });
  
  console.log('\n📦 Installing shared package dependencies...');
  execSync('cd packages/shared && npm install', { stdio: 'inherit' });
  
  console.log('\n📦 Installing UI package dependencies...');
  execSync('cd packages/ui && npm install', { stdio: 'inherit' });
  
  console.log('\n📦 Installing server dependencies...');
  execSync('cd apps/server && npm install', { stdio: 'inherit' });
  
  console.log('\n📦 Installing mobile dependencies...');
  execSync('cd apps/mobile && npm install', { stdio: 'inherit' });
  
  console.log('\n✅ All dependencies installed successfully!');
  console.log('\n🎯 Next steps:');
  console.log('1. Set up your environment variables');
  console.log('2. Run: npm run dev (to start all services)');
  console.log('3. Or run individual services:');
  console.log('   - npm run dev:mobile');
  console.log('   - npm run dev:server');
  
} catch (error) {
  console.error('❌ Setup failed:', error.message);
  process.exit(1);
}

