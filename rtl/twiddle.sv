module twiddle(
  input  logic [4:0] addr,
  output logic signed [15:0] w_re,
  output logic signed [15:0] w_im
);
  always_comb begin
    case(addr)
      5'd0: begin w_re=16'sd16384; w_im=16'sd0; end
      5'd1: begin w_re=16'sd16305; w_im=-16'sd1606; end
      5'd2: begin w_re=16'sd16069; w_im=-16'sd3196; end
      5'd3: begin w_re=16'sd15679; w_im=-16'sd4756; end
      5'd4: begin w_re=16'sd15137; w_im=-16'sd6270; end
      5'd5: begin w_re=16'sd14449; w_im=-16'sd7723; end
      5'd6: begin w_re=16'sd13623; w_im=-16'sd9102; end
      5'd7: begin w_re=16'sd12665; w_im=-16'sd10394; end
      5'd8: begin w_re=16'sd11585; w_im=-16'sd11585; end
      5'd9: begin w_re=16'sd10394; w_im=-16'sd12665; end
      5'd10: begin w_re=16'sd9102; w_im=-16'sd13623; end
      5'd11: begin w_re=16'sd7723; w_im=-16'sd14449; end
      5'd12: begin w_re=16'sd6270; w_im=-16'sd15137; end
      5'd13: begin w_re=16'sd4756; w_im=-16'sd15679; end
      5'd14: begin w_re=16'sd3196; w_im=-16'sd16069; end
      5'd15: begin w_re=16'sd1606; w_im=-16'sd16305; end
      5'd16: begin w_re=16'sd0; w_im=-16'sd16384; end
      5'd17: begin w_re=-16'sd1606; w_im=-16'sd16305; end
      5'd18: begin w_re=-16'sd3196; w_im=-16'sd16069; end
      5'd19: begin w_re=-16'sd4756; w_im=-16'sd15679; end
      5'd20: begin w_re=-16'sd6270; w_im=-16'sd15137; end
      5'd21: begin w_re=-16'sd7723; w_im=-16'sd14449; end
      5'd22: begin w_re=-16'sd9102; w_im=-16'sd13623; end
      5'd23: begin w_re=-16'sd10394; w_im=-16'sd12665; end
      5'd24: begin w_re=-16'sd11585; w_im=-16'sd11585; end
      5'd25: begin w_re=-16'sd12665; w_im=-16'sd10394; end
      5'd26: begin w_re=-16'sd13623; w_im=-16'sd9102; end
      5'd27: begin w_re=-16'sd14449; w_im=-16'sd7723; end
      5'd28: begin w_re=-16'sd15137; w_im=-16'sd6270; end
      5'd29: begin w_re=-16'sd15679; w_im=-16'sd4756; end
      5'd30: begin w_re=-16'sd16069; w_im=-16'sd3196; end
      5'd31: begin w_re=-16'sd16305; w_im=-16'sd1606; end
      default: begin w_re=16'sd16384; w_im=16'sd0; end
    endcase
  end
endmodule
