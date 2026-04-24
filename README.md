# EyeSpy AI - Visual Assistant for the Visually Impaired

A production-ready Flutter app designed to help visually impaired users navigate the world using AI-powered scene analysis and voice interaction. It is designed to empower visually impaired users with real-time, AI-driven spatial awareness. Powered by Gemini 3 Flash, it translates the visual world into actionable auditory and haptic feedback.

## 📱 Download Android APK (Full Experience)
- The APK File for Android build-[https://drive.google.com/drive/folders/1DCZ1BqeuDrVHSTRq50UOA9ErKXuJVuQI?usp=drive_link](url)

## Web App URL(Firebase Hosting)(UI Preview)
-https://gen-lang-client-0367442360.web.app/

## Disclaimer
-"Our solution is optimized for Android Mobile Hardware to ensure real-time portable safety for the visually impaired. The Web Link is a cross-platform preview of our UI. Web version may have audio restrictions or problems in gesture controlled AI response due to browser security policies and restrictions in hardware access. For the full high-speed user experience with voice, camera and AI response controlled by gestures, we recommend the Android APK."


## 🚀 Features

### Core Functionality
- **Full-Screen Camera Viewfinder** - Real-time camera preview with accessible UI
- **5 Analysis Modes**:
  - 🔍 **General** - Comprehensive scene description with clock positions
  - 💵 **Currency** - Identify bills and coins with denominations
  - 📝 **Text (OCR)** - Read visible text from signs, documents, labels. Enhanced Gemini 3 precision for handwriting and complex document layouts.
  - 🎨 **Color** - Identify colors of objects in the scene. Natural language color identification
  - 📱 **QR Scan** - Detect and extract QR code information

### Next-Gen AI Integration
1. **Gemini 3 Flash Engine**: Leveraging PhD-level reasoning for 15% better accuracy in complex OCR and spatial tasks.

2. **Minimal Latency "Thinking"**: Configured with thinkingLevel: MINIMAL to provide near-instant scene descriptions suitable for real-time movement.

3. **Contextual QR Intelligence**: Beyond raw URLs, the AI summarizes link destinations (e.g., "This is a restaurant menu") before opening them.


### Advanced Accessibility (TalkBack Optimized)
1. **TalkBack Semantic Layer**: Uses Semantics.onTap to resolve the common double-tap conflict between system screen readers and custom app gestures.

2. **Gesture Navigation**: Support for horizontal swipes to cycle through analysis modes without hunting for buttons.

3. **Safety-First Navigation**: A voice-handoff system that confirms directions and destination before switching to Google Maps, preventing "app-switch shock".

4. **Lifecycle Management**: Integrated WidgetsBindingObserver to kill voice and camera processes immediately upon closing the app, preventing "ghost audio" loops.


### Accessibility Features
- **Voice Interface**:
  - Text-to-Speech welcome greeting and result announcements
  - Speech-to-Text for asking custom questions
- **Haptic Feedback** - Tactile confirmation for all actions
- **Clock System Navigation** - Spatial awareness using clock positions (12 o'clock = top, 3 o'clock = right, etc.)
- **Semantic Labels** - Full TalkBack/VoiceOver support
- **High-Contrast UI** - Maximum visibility for low vision users

### Interactions
- **Double Tap** - Analyze current scene with selected mode
- **Long Press** - Activate voice input to ask custom questions
- **Swipe between Mode Buttons** - Switch between analysis modes with voice confirmation

## 🔧 Setup Instructions

### 1. Install Dependencies
The project already includes all necessary packages in `pubspec.yaml`. Run:
```bash
flutter pub get
```

### 2. Configure Gemini AI
Open `lib/pages/home_page.dart` and replace the API key on line 34:
```dart
static const String _apiKey = 'YOUR_GEMINI_API_KEY_HERE';
```

**To get your Gemini API key:**
1. Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Create a new API key
4. Copy and paste it into the code

### 3. Platform-Specific Configuration

#### Android
✅ Already configured with:
- Camera permission
- Microphone permission
- Internet permission
- Haptic feedback permission

#### iOS
✅ Already configured with:
- Camera usage description
- Microphone usage description
- Speech recognition usage description

## 📱 How to Use

### First Launch
1. Grant camera and microphone permissions when prompted
2. Wait for the welcome greeting: "Welcome to EyeSpy AI..."
3. Point the camera at your surroundings

### Analyzing the Scene
1. Select a mode from one of the 5 buttons at the bottom by swiping left or right.
2. Point camera at the subject
3. **Double tap** anywhere on the screen
4. Wait for the analysis and listen to the spoken description

### Asking Custom Questions
1. **Long press** anywhere on the screen
2. Wait for "Listening"
3. Ask your question (e.g., "What color is the object in front of me?")
4. Release when done speaking
5. Listen to the AI's answer

### TalkBack Optimized Gesture Layer:
 A custom interaction system that bypasses standard screen-reader conflicts using horizontal swipes and semantic taps. When Talk Back is enabled users have to follow:
1. **Single tap**-to select the camera viewfinder, followed by:
2. **Double tap**- to analyze the scene.
3. **Double tap** and hold- for voice commands.


## 🎯 Analysis Mode Examples

### General Mode
*"A wooden chair is positioned at 2 o'clock, approximately 5 feet away. A table is at 10 o'clock with a coffee cup on top..."*

### Currency Mode
*"One US twenty dollar bill detected at center of frame. Denomination: $20 USD."*

### Text Mode
*"Text reads: EXIT - Top of frame. Open 9AM-5PM - Bottom left corner."*

### Color Mode
*"Blue wall at 12 o'clock covering background. Red chair at 3 o'clock. Green plant at 9 o'clock."*

### QR Scan Mode
*"QR code detected at center. Content: https://example.com"*

## 🎨 Design Features

- **Sleek Modern UI** - High-contrast colors, no Material Design
- **Generous Spacing** - Easy touch targets for accessibility
- **Elegant Typography** - Google Fonts (Inter) for readability
- **Bold Visual Indicators** - Clear active/inactive states
- **Responsive Layout** - Adapts to different screen sizes

## 🔒 Privacy & Permissions

This app requires:
- **Camera** - To capture images for AI analysis
- **Microphone** - For voice questions via speech recognition
- **Internet** - To communicate with Gemini AI API

**Data Privacy:**
- Images are processed in real-time and sent to Google's Gemini API
- No images are stored locally or on servers
- Voice recordings are processed on-device when possible

## 🛠️ Technical Stack

- **Framework**: Flutter 3.x
- **AI Model**: Google Gemini-3-flash-preview
- **Camera**: camera package (0.11.2+1)
- **TTS**: flutter_tts (4.0.0)
- **STT**: speech_to_text (7.0.0)
- **Permissions**: permission_handler (12.0.0)
- **AI Integration**: google_generative_ai (0.4.7)


## 🐛 Troubleshooting

### Camera not initializing
- Ensure camera permissions are granted
- Restart the app
- Check device has a working camera

### Voice recognition not working
- Ensure microphone permission is granted
- Check device volume is not muted
- Speak clearly and close to the device

### AI analysis fails
- Verify your Gemini API key is correct
- Ensure internet connection is active
- Check Google AI Studio for API quota

### No voice output
- Check device volume
- Ensure text-to-speech is initialized
- Restart the app

## 📄 License

This project is open source and available for educational and accessibility purposes.

## 🙏 Acknowledgments

Built with Flutter for maximum cross-platform accessibility, powered by Google's Gemini AI for intelligent scene understanding.
