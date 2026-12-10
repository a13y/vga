<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

The design generates a pixel-art ocean scene. The `hvsync_generator` provides the current screen coordinates (`pix_x`, `pix_y`) and indicates when a pixel is in the visible area.

The design uses coordinate ranges to draw a light-blue sky, clouds, a sun, a blue sea, waves, and two sailboats. The boats move horizontally and reverse direction when they reach the sides of the screen. Two wave patterns shift across the sea at different speeds, making the water appear to move.

The RGB output uses two bits for each colour channel. The colour signals and horizontal and vertical sync signals are sent through the `uo` pins.

## How to test

Run the design in the VGA Playground and view the VGA output. The scene should show the sky, sun, clouds, sea, moving waves, and two boats that travel back and forth.

For hardware testing, connect the TinyVGA PMOD to a compatible VGA display and power the design. No user input is needed.

## External hardware

- TinyVGA PMOD
- VGA-compatible display
