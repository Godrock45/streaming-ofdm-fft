module cmult(
  input  logic clk,
  input  logic rst,
  input  logic in_valid,
  input  logic signed [15:0] x_re,
  input  logic signed [15:0] x_im,
  input  logic signed [15:0] w_re,
  input  logic signed [15:0] w_im,
  output logic out_valid,
  output logic signed [15:0] y_re,
  output logic signed [15:0] y_im
);
  logic valid_d;
  logic signed [31:0] p_rr,p_ii,p_ri,p_ir;
  logic signed [32:0] s_re,s_im,r_re,r_im;

  function automatic logic signed [15:0] clamp(input logic signed [32:0] v);
    if(v>32767)begin
      clamp=16'h7fff;
    end
    else if(v<-32768)begin
      clamp=16'h8000;
    end
    else begin
      clamp=v[15:0];
    end
  endfunction

  assign s_re=p_rr-p_ii;
  assign s_im=p_ri+p_ir;
  assign r_re=(s_re+8192)>>>14;
  assign r_im=(s_im+8192)>>>14;

  always_ff @(posedge clk)begin
    p_rr<=x_re*w_re;
    p_ii<=x_im*w_im;
    p_ri<=x_re*w_im;
    p_ir<=x_im*w_re;
    y_re<=clamp(r_re);
    y_im<=clamp(r_im);
  end

  always_ff @(posedge clk)begin
    if(rst)begin
      valid_d<=0;
      out_valid<=0;
    end
    else begin
      valid_d<=in_valid;
      out_valid<=valid_d;
    end
  end
endmodule
