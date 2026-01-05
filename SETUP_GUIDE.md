# 🔑 EyeSpy AI - Quick Setup Guide

## Step 1: Get Your Gemini API Key

### Option A: Google AI Studio (Recommended - Free)
1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click "Create API Key"
4. Copy the key (starts with "AI...")

### Option B: Google Cloud Console (For Production)
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create or select a project
3. Enable the "Generative Language API"
4. Create credentials → API Key
5. Copy the key

## Step 2: Add API Key to Your App

1. Open `lib/pages/home_page.dart` in your code editor
2. Find line 34:
   ```dart
   static const String _apiKey = 'YOUR_GEMINI_API_KEY_HERE';
   ```
3. Replace `YOUR_GEMINI_API_KEY_HERE` with your actual API key:
   ```dart
   static const String _apiKey = 'AIzaSyAbCdEf1234567890GhIjKlMnOpQrStUvWx';
   ```
4. Save the file

## Step 3: Test the App

1. Run the app: `flutter run`
2. Grant camera and microphone permissions
3. Wait for the welcome message
4. Point camera at an object
5. Double-tap the screen
6. Listen for the AI description

## ⚠️ Important Notes

- **Never commit your API key to version control**
- **For production apps**, use environment variables or secure storage
- **Free tier limits**: Check Google AI Studio for usage quotas
- **Keep your key private**: Don't share screenshots or code containing the key

## 🔐 Security Best Practices (For Production)

### Use Environment Variables
1. Create a `.env` file (add to `.gitignore`):
   ```
   GEMINI_API_KEY=your_actual_key_here
   ```

2. Add `flutter_dotenv` package to `pubspec.yaml`:
   ```yaml
   dependencies:
     flutter_dotenv: ^5.1.0
   ```

3. Load in your app:
   ```dart
   import 'package:flutter_dotenv/flutter_dotenv.dart';
   
   void main() async {
     await dotenv.load();
     runApp(const MyApp());
   }
   
   // Access the key
   final apiKey = dotenv.env['GEMINI_API_KEY']!;
   ```

### Alternative: Use Backend Proxy
For maximum security, create a backend service that proxies requests to Gemini API, keeping your key server-side.

## 📊 API Usage & Costs

### Free Tier (Google AI Studio)
- 60 requests per minute
- 1,500 requests per day
- Perfect for development and testing

### Paid Tier (Google Cloud)
- Higher rate limits
- Pay-per-use pricing
- Required for production apps

## ✅ Verification Checklist

- [ ] API key obtained from Google AI Studio
- [ ] API key added to `home_page.dart`
- [ ] App runs without errors
- [ ] Camera permissions granted
- [ ] Microphone permissions granted
- [ ] Welcome message plays on launch
- [ ] Double-tap triggers analysis
- [ ] AI provides scene description
- [ ] Long press activates voice input
- [ ] Voice questions get responses

## 🆘 Common Issues

### "AI service not configured" message
- Check that your API key is correctly pasted
- Ensure there are no extra spaces or quotes
- Verify the key starts with "AI"

### "Analysis failed" error
- Check internet connection
- Verify API key is valid
- Check Google AI Studio for quota limits
- Review logs in Debug Console

### No response from AI
- Ensure image was captured successfully
- Check device has internet access
- Verify API key hasn't expired
- Check for rate limiting

## 🎓 Next Steps

Once setup is complete:
1. Test all 5 analysis modes (General, Currency, Text, Color, QR Scan)
2. Try asking custom questions via voice
3. Test with different lighting conditions
4. Explore the high-contrast accessibility features
5. Enable TalkBack/VoiceOver for full screen reader support

---

**Need Help?** Check the full README.md for detailed usage instructions and troubleshooting.