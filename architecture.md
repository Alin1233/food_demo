# AI Agents Architecture

This document describes the architecture of the AI agents and services used in the `food_demo` application for identifying food ingredients from images.

## Overview
The application utilizes multiple AI services to provide image-based food item recognition. Each service serves as an "agent" and follows a consistent interface pattern, making it predictable to swap or compare different AI models (like Generative AI vs Offline Vision vs Cloud Vision).

## Implemented Services

There are currently four AI agents implemented in the `lib/services/` directory:

1. **ClarifaiService** (`clarifai_service.dart`)
   - **Model:** `food-item-recognition` (Clarifai v2 API)
   - **Type:** Cloud Vision API
   - **Approach:** Sends a base64-encoded image to the Clarifai endpoint to predict concepts.

2. **GeminiService** (`gemini_service.dart`)
   - **Model:** `gemini-2.0-flash`
   - **Type:** Cloud Generative AI (LLM)
   - **Approach:** Acts as an LLM agent, taking a text prompt along with the image to strictly output a JSON array of ingredients and confidence values. Uses `google_generative_ai` SDK.

3. **HuggingFaceService** (`huggingface_service.dart`)
   - **Model:** `nateraw/food`
   - **Type:** Cloud Inference API
   - **Approach:** Sends raw binary image bytes to the Hugging Face router to leverage vision models for labeling. Handles model loading states gracefully.

4. **MLKitService** (`mlkit_service.dart`)
   - **Model:** Default Base Model for Image Labeling 
   - **Type:** On-device / Offline Vision
   - **Approach:** Uses local device resources (`google_mlkit_image_labeling`) to generate bounding box or full-image labels without network latency.

## Architectural Pattern

All agent services independently expose a standard asynchronous method signature:

```dart
Future<({List<Ingredient> data, String logs})> identifyIngredients(File imageFile)
```

### 1. Input Processing
- Accepts a standard `dart:io` `File` pointing to the user's image.
- Depending on the service, converts the file to base64, raw bytes, or a specific SDK wrapper (`InputImage`).

### 2. Output & Data Normalization
- The method strictly returns a Dart Record (Tuple): `({List<Ingredient> data, String logs})`.
- The `data` list contains mapped objects of type `Ingredient`.
- **Thresholding:** Services filter out results with a confidence score of less than `0.25` (`score > 0.25`). This guarantees the UI receives only reliable data regardless of the underlying engine.

### 3. Debugging & Transparency
- Each service injects a `DebugLogger` at the beginning of the transaction.
- The logger intercepts and caches: API usage (size, masked keys), HTTP Requests (URL, Header, Body shape), and HTTP Responses (Status codes, Raw payload).
- This internal log trail is immediately passed back in the `logs` tuple item. The UI can extract this to show developers or users precisely what the AI agent observed or failed at.

## Configuration & Secrets Management

External connectivity requires authentication keys, firmly uncoupled from the codebase:
- Relying on `flutter_dotenv`, the agents seek system environments or a `.env` file for:
  - `CLARIFAI_API_KEY`
  - `GEMINI_API_KEY`
  - `HUGGINGFACE_API_KEY`
- If no key is found, the agent gracefully returns an empty result alongside a `CRITICAL ERROR` log context.

## Authentication Architecture

The application implements secure user session persistence using **Firebase Authentication**.

### Google Sign-In Flow
- **Provider:** The application scopes authentication to the `GoogleSignIn` provider exclusively, allowing users to safely log in using their pre-existing Google credentials.
- **Service Segregation:** A dedicated `FirebaseAuthService` (`lib/services/firebase_auth_service.dart`) encapsulates all interactions with both the Google Identity API and the Firebase Auth instance. This encapsulates token payloads and credential exchange logic away from the UI.

### State Routing & Persistence
- The `AuthWrapper` (`lib/screens/auth_wrapper.dart`) acts as the root gateway for the application. Utilizing a `StreamBuilder`, it continuously listens to the `FirebaseAuth.instance.authStateChanges()` stream.
- **Logged Out State:** Renders the `LoginScreen`.
- **Logged In State:** Instantly routes the user to the `IngredientScreen`.
- Because Firebase natively encrypts and caches the persistent user token on the device, terminating and reopening the app will naturally skip the login screen without redundant API calls.
