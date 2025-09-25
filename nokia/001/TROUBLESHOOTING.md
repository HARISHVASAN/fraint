# Miles2Smiles Troubleshooting Guide

## Common Issues and Solutions

### 1. Expo Go App Issues

**Problem**: App crashes or shows errors in Expo Go
**Solution**: 
- Make sure you're using the latest version of Expo Go
- Clear Expo Go cache: Settings > Clear Cache
- Try scanning the QR code again

### 2. Metro Bundler Issues

**Problem**: Metro bundler fails to start
**Solution**:
```bash
cd apps/mobile
npx expo start --clear
```

### 3. Dependency Issues

**Problem**: Package installation fails
**Solution**:
```bash
# Clear npm cache
npm cache clean --force

# Delete node_modules and reinstall
rm -rf node_modules
npm install
```

### 4. Font Loading Issues

**Problem**: Fonts not loading properly
**Solution**: The simplified version uses system fonts. For custom fonts:
1. Download Inter font files
2. Place them in `apps/mobile/assets/fonts/`
3. Update the font loading in `_layout.tsx`

### 5. Plugin Errors

**Problem**: Expo plugin errors (expo-location, etc.)
**Solution**: The simplified version removes complex plugins. To add them back:
```bash
node restore-full.js
npm install
```

### 6. Network Issues

**Problem**: Can't connect to Metro bundler
**Solution**:
- Make sure your phone and computer are on the same WiFi network
- Try using the tunnel option: `npx expo start --tunnel`
- Check firewall settings

### 7. TypeScript Errors

**Problem**: TypeScript compilation errors
**Solution**:
```bash
npm run type-check
```

### 8. Performance Issues

**Problem**: App runs slowly
**Solution**:
- Close other apps on your phone
- Use a physical device instead of emulator
- Clear Expo Go cache

## Quick Fixes

### Reset Everything
```bash
# Stop the current process (Ctrl+C)
# Then run:
node setup-simple.js
npm run dev:mobile
```

### Check App Status
```bash
# See what's running
npm run

# Check mobile app specifically
cd apps/mobile
npx expo start --clear
```

### Update Dependencies
```bash
# Update Expo CLI
npm install -g @expo/cli@latest

# Update project dependencies
cd apps/mobile
npx expo install --fix
```

## Getting Help

1. **Check the terminal output** for specific error messages
2. **Look at the Metro bundler logs** in the terminal
3. **Try the simplified version first** before the full version
4. **Use Expo Go** instead of development builds initially

## Next Steps

Once the simplified version works:
1. Test basic navigation
2. Verify the app loads without errors
3. Then upgrade to full version: `node restore-full.js`

