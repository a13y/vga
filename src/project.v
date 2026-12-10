/*
 * Copyright (c) 2024 Uri Shaked
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_vga_example(
  input  wire [7:0] ui_in,
  output wire [7:0] uo_out,
  input  wire [7:0] uio_in,
  output wire [7:0] uio_out,
  output wire [7:0] uio_oe,
  input  wire       ena,
  input  wire       clk,
  input  wire       rst_n
);

  wire hsync;
  wire vsync;
  wire video_active;
  wire [9:0] pix_x;
  wire [9:0] pix_y;
  wire [1:0] R;
  wire [1:0] G;
  wire [1:0] B;

  assign uo_out = {hsync, B[0], G[0], R[0],
                   vsync, B[1], G[1], R[1]};

  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;

  hvsync_generator hvsync_gen(
    .clk(clk),
    .reset(~rst_n),
    .hsync(hsync),
    .vsync(vsync),
    .display_on(video_active),
    .hpos(pix_x),
    .vpos(pix_y)
  );

  // Boats move back and forth.
  reg [9:0] boat1_x;
  reg [9:0] boat2_x;
  reg boat1_right;
  reg boat2_right;

  // Two wave phases advance at different speeds.
  reg [5:0] wave_phase1;
  reg [5:0] wave_phase2;

  always @(posedge vsync or negedge rst_n) begin
    if (!rst_n) begin
      boat1_x     <= 10'd30;
      boat1_right <= 1'b1;
      boat2_x     <= 10'd500;
      boat2_right <= 1'b0;

      wave_phase1 <= 6'd0;
      wave_phase2 <= 6'd0;
    end else begin
      // Boat 1 bounces between the left and right sides.
      if (boat1_right) begin
        if (boat1_x >= 10'd540) begin
          boat1_x     <= 10'd540;
          boat1_right <= 1'b0;
        end else begin
          boat1_x <= boat1_x + 10'd1;
        end
      end else begin
        if (boat1_x <= 10'd20) begin
          boat1_x     <= 10'd20;
          boat1_right <= 1'b1;
        end else begin
          boat1_x <= boat1_x - 10'd1;
        end
      end

      // Boat 2 bounces in the opposite direction.
      if (boat2_right) begin
        if (boat2_x >= 10'd540) begin
          boat2_x     <= 10'd540;
          boat2_right <= 1'b0;
        end else begin
          boat2_x <= boat2_x + 10'd1;
        end
      end else begin
        if (boat2_x <= 10'd20) begin
          boat2_x     <= 10'd20;
          boat2_right <= 1'b1;
        end else begin
          boat2_x <= boat2_x - 10'd1;
        end
      end

      // The second wave pattern moves faster.
      wave_phase1 <= wave_phase1 + 6'd1;
      wave_phase2 <= wave_phase2 + 6'd2;
    end
  end

  // X coordinates relative to each boat
  wire [9:0] rel_x1 = pix_x - boat1_x;
  wire [9:0] rel_x2 = pix_x - boat2_x;

  wire ocean = (pix_y >= 10'd190);

  // Pixel-art sun
  wire sun =
      (pix_x >= 10'd500 && pix_x < 10'd548 &&
       pix_y >= 10'd45  && pix_y < 10'd93);

  // Pixel-art clouds
  wire cloud1 =
      ((pix_x >= 10'd90  && pix_x < 10'd145 &&
        pix_y >= 10'd85  && pix_y < 10'd105) ||
       (pix_x >= 10'd110 && pix_x < 10'd165 &&
        pix_y >= 10'd70  && pix_y < 10'd95)  ||
       (pix_x >= 10'd140 && pix_x < 10'd180 &&
        pix_y >= 10'd85  && pix_y < 10'd105));

  wire cloud2 =
      ((pix_x >= 10'd320 && pix_x < 10'd370 &&
        pix_y >= 10'd125 && pix_y < 10'd145) ||
       (pix_x >= 10'd340 && pix_x < 10'd395 &&
        pix_y >= 10'd110 && pix_y < 10'd135) ||
       (pix_x >= 10'd375 && pix_x < 10'd410 &&
        pix_y >= 10'd125 && pix_y < 10'd145));

  // Shift the horizontal wave patterns each frame.
  wire [5:0] moving_x1 = pix_x[5:0] + wave_phase1;
  wire [5:0] moving_x2 = pix_x[5:0] + wave_phase2;

  wire wave1 =
      ocean &&
      (pix_y[4:0] >= 5'd4 && pix_y[4:0] <= 5'd7) &&
      (moving_x1 >= 6'd8 && moving_x1 < 6'd40);

  wire wave2 =
      ocean &&
      (pix_y[4:0] >= 5'd20 && pix_y[4:0] <= 5'd23) &&
      (moving_x2 >= 6'd24 && moving_x2 < 6'd56);

  // Boat 1 hull
  wire hull1 =
      (rel_x1 < 10'd82 &&
       pix_y >= 10'd270 && pix_y < 10'd284);

  // Boat 1 sails: narrow at the top and wide at the bottom
  wire sail1 =
      // Large sail
      (rel_x1 >= 10'd33 && rel_x1 < 10'd38 &&
       pix_y >= 10'd220 && pix_y < 10'd230) ||
      (rel_x1 >= 10'd28 && rel_x1 < 10'd38 &&
       pix_y >= 10'd230 && pix_y < 10'd240) ||
      (rel_x1 >= 10'd23 && rel_x1 < 10'd38 &&
       pix_y >= 10'd240 && pix_y < 10'd250) ||
      (rel_x1 >= 10'd8  && rel_x1 < 10'd38 &&
       pix_y >= 10'd250 && pix_y < 10'd270) ||

      // Smaller sail
      (rel_x1 >= 10'd42 && rel_x1 < 10'd47 &&
       pix_y >= 10'd240 && pix_y < 10'd250) ||
      (rel_x1 >= 10'd42 && rel_x1 < 10'd52 &&
       pix_y >= 10'd250 && pix_y < 10'd260) ||
      (rel_x1 >= 10'd42 && rel_x1 < 10'd62 &&
       pix_y >= 10'd260 && pix_y < 10'd270);

  wire mast1 =
      (rel_x1 >= 10'd37 && rel_x1 < 10'd40 &&
       pix_y >= 10'd215 && pix_y < 10'd271);

  // Boat 2 hull
  wire hull2 =
      (rel_x2 < 10'd68 &&
       pix_y >= 10'd355 && pix_y < 10'd369);

  // Boat 2 sails: narrow at the top and wide at the bottom
  wire sail2 =
      // Large sail
      (rel_x2 >= 10'd29 && rel_x2 < 10'd34 &&
       pix_y >= 10'd310 && pix_y < 10'd320) ||
      (rel_x2 >= 10'd24 && rel_x2 < 10'd34 &&
       pix_y >= 10'd320 && pix_y < 10'd330) ||
      (rel_x2 >= 10'd18 && rel_x2 < 10'd34 &&
       pix_y >= 10'd330 && pix_y < 10'd355) ||

      // Smaller sail
      (rel_x2 >= 10'd38 && rel_x2 < 10'd43 &&
       pix_y >= 10'd330 && pix_y < 10'd340) ||
      (rel_x2 >= 10'd38 && rel_x2 < 10'd50 &&
       pix_y >= 10'd340 && pix_y < 10'd355);

  wire mast2 =
      (rel_x2 >= 10'd33 && rel_x2 < 10'd36 &&
       pix_y >= 10'd305 && pix_y < 10'd356);

  wire any_sail = sail1 || sail2;
  wire any_mast = mast1 || mast2;
  wire any_hull = hull1 || hull2;

  // Red channel: no red in the ocean, so it stays blue.
  assign R = !video_active         ? 2'b00 :
             any_mast              ? 2'b00 :
             any_hull              ? 2'b10 :
             any_sail              ? 2'b11 :
             (cloud1 || cloud2)    ? 2'b11 :
             sun                   ? 2'b11 :
             ocean                 ? 2'b00 :
                                     2'b01;

  assign G = !video_active         ? 2'b00 :
             any_mast              ? 2'b00 :
             any_hull              ? 2'b01 :
             any_sail              ? 2'b11 :
             (cloud1 || cloud2)    ? 2'b11 :
             sun                   ? 2'b10 :
             ocean                 ? 2'b01 :
                                     2'b10;

  assign B = !video_active         ? 2'b00 :
             any_mast              ? 2'b00 :
             any_hull              ? 2'b00 :
             any_sail              ? 2'b11 :
             (cloud1 || cloud2)    ? 2'b11 :
             sun                   ? 2'b00 :
             wave1                 ? 2'b11 :
             wave2                 ? 2'b10 :
             ocean                 ? 2'b11 :
                                     2'b11;
                                     
  wire _unused_ok = &{ena, ui_in, uio_in};

endmodule