# FlipBlurText Widget

A minimal, high-quality Flutter widget that creates a **"flip-blur" text animation**, similar to the popular Framer Motion effect used in modern web design.

## Features

- **Staggered Animation**: Letters animate sequence-by-sequence with a natural, organic flow.
- **Micro-Interactions**: Combines blur, opacity, and vertical slide for a premium feel.
- **Spring Physics**: The entire container springs into place while letters cascade in.
- **Optimized Timing**: Automatically calculates timing to prevent word overlap and ensure smooth transitions.
- **Controller-Driven**: Full control over when to play or reset the animation.
- **Zero Dependencies**: Pure Flutter implementation (only requires `flutter/material.dart`).

## Installation

Simply copy the `flip_blur_text.dart` file into your project's widget directory:

`lib/widgets/flip_blur_text.dart`

## Usage

### 1. Initialize Controller
Create a `FlipBlurTextController` in your stateful widget.

```dart
final FlipBlurTextController _controller = FlipBlurTextController();
```

### 2. Add Widget
Add the `FlipBlurText` widget to your tree.

```dart
FlipBlurText(
  text: "Hello World",
  controller: _controller,
  textStyle: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
),
```

### 3. Trigger Animation
Call `.play()` on the controller to start the animation.

```dart
ElevatedButton(
  onPressed: () => _controller.play(),
  child: Text("Animate"),
)
```

## Customization

| Property | Type | Description | Default |
|----------|------|-------------|---------|
| `text` | `String` | The text string to animate. | **Required** |
| `controller` | `FlipBlurTextController` | Controller to trigger play/reset. | **Required** |
| `textStyle` | `TextStyle?` | Style for the text. | `null` |
| `textAlign` | `TextAlign` | Alignment of the text within the container. | `TextAlign.center` |
| `startDelay` | `Duration` | Delay before the animation starts. Useful for sequencing multiple lines. | `Duration.zero` |

## sequencing Example

You can sequence multiple lines by setting a `startDelay` on the second widget.

```dart
// First line starts immediately
FlipBlurText(
  text: "Headline",
  controller: _controller1,
),

// Second line starts after 1.5 seconds
FlipBlurText(
  text: "Subtext description...",
  controller: _controller2,
  startDelay: Duration(milliseconds: 1500),
),
```
