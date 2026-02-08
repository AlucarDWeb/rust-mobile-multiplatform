# Rust Multiplatform Proof of Concept

Shared Rust core with native iOS (SwiftUI) and Android (Jetpack Compose) UIs, using UniFFI for cross-language bindings.

## Prerequisites

```bash
# Install Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Add iOS targets (macOS only)
rustup target add aarch64-apple-ios aarch64-apple-ios-sim x86_64-apple-ios

# Add Android targets
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
```

### Android NDK

```bash
# Via Android Studio: SDK Manager > SDK Tools > NDK (Side by side)
# Or via package manager (Arch Linux):
sudo pacman -S android-ndk

export ANDROID_NDK_HOME=/path/to/ndk
```

## Building

### iOS (macOS only)

```bash
cd notes_core

# Build for device and simulator
cargo build --release --target aarch64-apple-ios
cargo build --release --target aarch64-apple-ios-sim

# Generate Swift bindings
cargo run --bin uniffi-bindgen generate \
    --library target/aarch64-apple-ios/release/libnotes_core.a \
    --language swift \
    --out-dir ../NotesApp_iOS/NotesApp/Generated
```

Then open `NotesApp_iOS/NotesApp.xcodeproj` in Xcode and run (Cmd+R).

### Android

```bash
cd notes_core

# Build for Android architectures
cargo build --release --target aarch64-linux-android
cargo build --release --target armv7-linux-androideabi
cargo build --release --target x86_64-linux-android

# Copy .so libraries to Android project
cp target/aarch64-linux-android/release/libnotes_core.so \
    ../NotesApp_android/NotesApp/app/src/main/jniLibs/arm64-v8a/
cp target/armv7-linux-androideabi/release/libnotes_core.so \
    ../NotesApp_android/NotesApp/app/src/main/jniLibs/armeabi-v7a/
cp target/x86_64-linux-android/release/libnotes_core.so \
    ../NotesApp_android/NotesApp/app/src/main/jniLibs/x86_64/

# Generate Kotlin bindings
cargo run --bin uniffi-bindgen generate \
    --library target/aarch64-linux-android/release/libnotes_core.so \
    --language kotlin \
    --out-dir ../NotesApp_android/NotesApp/app/src/main/java
```

Then open `NotesApp_android/NotesApp` in Android Studio and run.
