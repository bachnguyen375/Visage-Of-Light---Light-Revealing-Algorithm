# Light Revealing Algorithm - VISAGE OF LIGHT

## Description

An interactive algorithm made in **Processing** that transforms images through dynamic brightness thresholding, color manipulation, and particle distribution effects.

---

## Features

- **Dynamic Threshold Adjustment**: Real-time brightness threshold evolution
- **Interactive Controls**: Multiple parameters can be adjusted during runtime
- **Particle System**: Bright pixels are distributed as particles with directional movement
- **Light Centering System**: Use java math to calculate the line from pixel to the center of the piece
- **Customizable Effects**: Various artistic effects can be toggled and modified

---

## How to Use

1. Place your input image in the data folder (remember to rename the file to be suitable with the code load function)
2. Run the sketch
3. Watch the transformation process unfold automatically
4. Use keyboard controls to modify parameters in real-time
5. Press '6' to reset and start over

---

## Shortcut Explain

| Key | Function |
|-----|----------|
| `1` | Pause animation |
| `2` | Resume animation |
| `3` | Toggle frame rate (30/60 FPS) |
| `4` | Toggle particle distribution density (1/50 vs 1/10) |
| `5` | Toggle line transparency (20/100 alpha) |
| `6` | Reset to original image |
| `7` | Toggle maximum brightness threshold (180/210) |

---

## Parameters Overview

- `threshold`: Starting brightness threshold (50)
- `maxThreshold`: Maximum brightness threshold (180-210)
- `step`: Threshold increment speed (1.5)
- `brightenStep`: Bright pixel enhancement factor (1.03)
- `grayFactor`: Grayscale interpolation factor
- `density`: Line transparency (20-100)
- `particleDistribution`: Particle scattering probability (10-50)
- `rate`: Frame rate (30-60)

---

## Code Overview

- **`imageFill()`**: Fill the image with random rgb color below a threshold brightness
- **`averageLine()`**: Gradually average out the line color
- **`fractal()`**: Iterate over the image pixels and place random bright pixel
- **`sortRow()`**: Make an array storing smaller array[pixel location, pixel color] and distribute the pixel from the bright area randomly over the row
- **`movement()`**: Draw a line from the pixel to the center 

---

## Dependencies

- Processing 4.x or higher
- Java (comes bundled with Processing)

---

## Notes

- Added Movement() function to drag the light into the center, visualizing refraction of light
# Visage-Of-Light---Light-Revealing-Algorithm
