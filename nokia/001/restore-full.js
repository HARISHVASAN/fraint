const fs = require('fs');

console.log('🔄 Restoring full package configurations...\n');

try {
  // Restore original files
  if (fs.existsSync('package-original.json')) {
    fs.copyFileSync('package-original.json', 'package.json');
    console.log('✅ Restored root package.json');
  }
  
  if (fs.existsSync('packages/shared/package-original.json')) {
    fs.copyFileSync('packages/shared/package-original.json', 'packages/shared/package.json');
    console.log('✅ Restored shared package.json');
  }
  
  if (fs.existsSync('apps/mobile/package-original.json')) {
    fs.copyFileSync('apps/mobile/package-original.json', 'apps/mobile/package.json');
    console.log('✅ Restored mobile package.json');
  }
  
  if (fs.existsSync('apps/mobile/app-original.json')) {
    fs.copyFileSync('apps/mobile/app-original.json', 'apps/mobile/app.json');
    console.log('✅ Restored mobile app.json');
  }

  console.log('\n✅ Full configuration restored!');
  console.log('📦 You can now run: npm install');
  
} catch (error) {
  console.error('❌ Restore failed:', error.message);
  process.exit(1);
}
