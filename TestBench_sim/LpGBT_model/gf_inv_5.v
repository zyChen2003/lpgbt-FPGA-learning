module gf_inv_5(op, res);
	
	input      [4:0] op;
	output reg [4:0] res;

	always @(*) begin
		case(op) 
			5'd0 : 
				res  = 5'd0;
			5'd1 : 
				res  = 5'd1;
			5'd2 : 
				res  = 5'd18;
			5'd3 : 
				res  = 5'd28;
			5'd4 : 
				res  = 5'd9;
			5'd5 :
				res  = 5'd23;
			5'd6 :
				res  = 5'd14;
			5'd7 : 
				res  = 5'd12;
			5'd8 : 
				res  = 5'd22;
			5'd9 : 
				res  = 5'd4;
			5'd10 : 
				res  = 5'd25;
			5'd11 : 
				res  = 5'd16;
			5'd12 : 
				res  = 5'd7;
			5'd13 : 
				res  = 5'd15;
			5'd14 : 
				res  = 5'd6;
			5'd15 : 
				res  = 5'd13;
			5'd16 : 
				res  = 5'd11;
			5'd17 : 
				res  = 5'd24;
			5'd18 : 
				res  = 5'd2;
			5'd19 : 
				res  = 5'd29;
			5'd20 : 
				res  = 5'd30;
			5'd21 : 
				res  = 5'd26;
			5'd22 : 
				res  = 5'd8;
			5'd23 : 
				res  = 5'd5;
			5'd24 : 
				res  = 5'd17;
			5'd25 : 
				res  = 5'd10;
			5'd26 : 
				res  = 5'd21;
			5'd27 : 
				res  = 5'd31;
			5'd28 : 
				res  = 5'd3;
			5'd29 : 
				res  = 5'd19;
			5'd30 : 
				res  = 5'd20;
			5'd31 : 
				res  = 5'd27;
		endcase
	end
endmodule
			
