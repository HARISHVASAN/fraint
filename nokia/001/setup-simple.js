const { execSync } = require('child_process');
const fs = require('fs');

console.log('🚀 Setting up Miles2Smiles (Simplified Version)...\n');

try {
  // Backup original package.json files
  console.log('📦 Backing up original package.json files...');
  if (fs.existsSync('package.json')) {
    fs.copyFileSync('package.json', 'package-original.json');
  }
  if (fs.existsSync('packages/shared/package.json')) {
    fs.copyFileSync('packages/shared/package.json', 'packages/shared/package-original.json');
  }
  if (fs.existsSync('apps/mobile/package.json')) {
    fs.copyFileSync('apps/mobile/package.json', 'apps/mobile/package-original.json');
  }
  if (fs.existsSync('apps/mobile/app.json')) {
    fs.copyFileSync('apps/mobile/app.json', 'apps/mobile/app-original.json');
  }

  // Use simplified package.json files
  console.log('📦 Using simplified package configurations...');
  fs.copyFileSync('package-simple.json', 'package.json');
  fs.copyFileSync('packages/shared/package-simple.json', 'packages/shared/package.json');
  fs.copyFileSync('apps/mobile/package-simple.json', 'apps/mobile/package.json');
  fs.copyFileSync('apps/mobile/app-simple.json', 'apps/mobile/app.json');
  fs.copyFileSync('apps/mobile/app/_layout-simple.tsx', 'apps/mobile/app/_layout.tsx');
  fs.copyFileSync('apps/mobile/app/index-simple.tsx', 'apps/mobile/app/index.tsx');

  // Install root dependencies
  console.log('📦 Installing root dependencies...');
  execSync('npm install', { stdio: 'inherit' });

  // Install shared package
  console.log('📦 Installing shared package...');
  execSync('cd packages/shared && npm install', { stdio: 'inherit' });

  // Install mobile app
  console.log('📦 Installing mobile app dependencies...');
  execSync('cd apps/mobile && npm install', { stdio: 'inherit' });

  console.log('\n✅ Simplified setup complete!');
  console.log('\n🎯 You can now run:');
  console.log('  npm run dev:mobile  (to start the mobile app)');
  console.log('  npm run dev:server  (to start the server)');
  console.log('\n📝 To restore full functionality later, run:');
  console.log('  node restore-full.js');

} catch (error) {
  console.error('❌ Setup failed:', error.message);
  console.log('\n🔄 Restoring original files...');
  
  // Restore original files
  if (fs.existsSync('package-original.json')) {
    fs.copyFileSync('package-original.json', 'package.json');
  }
  if (fs.existsSync('packages/shared/package-original.json')) {
    fs.copyFileSync('packages/shared/package-original.json', 'packages/shared/package.json');
  }
  if (fs.existsSync('apps/mobile/package-original.json')) {
    fs.copyFileSync('apps/mobile/package-original.json', 'apps/mobile/package.json');
  }
  
  process.exit(1);
}
