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
- The `AuthWrapper` (`lib/screens/auth_wrapper.dart`) acts as the root gateway for the application. Utilizing Riverpod's `StreamProvider`, it continuously watches the `FirebaseAuth` stream state safely and concurrently.
- **Logged Out State:** Renders the `LoginScreen`.
- **Logged In State:** Instantly routes the user to the `IngredientScreen`.
- Because Firebase natively encrypts and caches the persistent user token on the device, terminating and reopening the app will naturally skip the login screen without redundant API calls.

## UI State Management

The application strictly separates business logic from UI paint cycles using **Riverpod**.
- Stateful tracking of Image capture, Loading blocks, and API payloads has entirely shifted out of monolithic `StatefulWidgets`.
- `IngredientNotifier` serves as the centralized UI-agnostic controller, which allows users to safely mutate, override, edit, or add manual entries to the AI-generated arrays dynamically without breaking state alignment.

## Recipe Engine Architecture

The application routes its finalized ingredient arrays downstream to the **Spoonacular Food API** to calculate optimal meals based on your literal inventory.

### Service Layer
- `SpoonacularService` converts the array map generated by the AI agent into comma-joined endpoints to execute robust HTTP "What's in my fridge?" searches.
- Resulting JSON cascades into immutable data types:
  - `RecipeSummary`: Houses the lightweight card data (Id, Image, Used Ingredients vs Missed Ingredients count).
  - `RecipeDetail`: Specifically extracts and parses the deep analytical cooking steps, and isolates extended ingredients into strict string measurements (e.g., '250g', '2 cloves').

### State & Caching
- Network transactions are completely declarative using `FutureProviderFamily` bindings. 
- Custom queries are passed into the Riverpod Provider strictly as concatenated strings (rather than Lists) to safely enforce Dart's value-equality checking. This intelligently caches previous outputs, preventing recursive infinite loading-loop anomalies, effectively safeguarding the Spoonacular daily limits structurally natively.

## Theming & UI Architecture

The application implements a centralized, organic **global theme** to ensure UI components consistently inherit the intended styling and typography constraints automatically without hardcoded attributes blocking adjustments.

### 1. Global AppTheme Provider 
- A singular configuration instance `AppTheme.lightTheme` (`lib/theme.dart`) controls the overall `MaterialApp` baseline. 
- Component constructors (`AppBar`, `ElevatedButton`, `FloatingActionButton`, `Card`) rely natively on inherited states mapped inside the theme tree (`ElevatedButtonThemeData`, `CardThemeData`) instead of localized hardcoded coloring rules.

### 2. Custom Color Palette 
We leverage a strongly typed wrapper class `AppColors` encapsulating four primary vectors curated for a culinary aesthetic:
- **Red/Flame (`#C44A3A`)**: Handles the core branding (AppBars, primary interactive items).
- **Pumpkin/Orange (`#D97A2B`)**: Handles overlapping secondary elements (FABs).
- **Sand/Yellow (`#F2D479`)**: Warms the backdrop of `Card` elements and background scaffolding.
- **Leaf/Green (`#6FAF4F`)**: Used for semantic 'Success' triggers across UI boundaries.

### 3. Typography & Google Fonts
To maintain visual hierarchy and style, typography overrides execute dynamically relying on the `google_fonts` cache package:
- **Playfair Display**: Bound specifically to `Theme.of(context).textTheme` (including Display, Headline, and Title tiers) enforcing an elegant, serif, menu-like layout.
- **Lato**: Enforces extreme legibility for body metrics including recipes blocks and ingredients strings mapped across list tiles.
