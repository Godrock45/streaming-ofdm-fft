module butterfly(
  input  logic signed [15:0] a_re,
  input  logic signed [15:0] a_im,
  input  logic signed [15:0] b_re,
  input  logic signed [15:0] b_im,
  output logic signed [15:0] sum_re,
  output logic signed [15:0] sum_im,
  output logic signed [15:0] dif_re,
  output logic signed [15:0] dif_im
);
  logic signed [16:0] s_re,s_im,d_re,d_im;

  assign s_re=a_re+b_re;
  assign s_im=a_im+b_im;
  assign d_re=a_re-b_re;
  assign d_im=a_im-b_im;

  assign sum_re=s_re[16:1];
  assign sum_im=s_im[16:1];
  assign dif_re=d_re[16:1];
  assign dif_im=d_im[16:1];
endmodule
