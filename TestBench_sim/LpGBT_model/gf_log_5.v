module gf_log_5(op, err, res);
	
	input      [4:0] op;
	output reg       err;
	output reg [4:0] res;

	always @(*) begin
		case(op)
			5'd0 :
			begin 
				err  = 1;
				res  = 5'd0;
			end

			5'd1 : 
			begin
				err  = 0;
				res  = 5'd0;
			end

			5'd2 : 
			begin
				err  = 0;
				res  = 5'd1;
			end

			5'd3 : 
			begin
				err  = 0;
				res  = 5'd18;
			end

			5'd4 : 
			begin
				err  = 0;
				res  = 5'd2;
			end

			5'd5 : 
			begin
				err  = 0;
				res  = 5'd5;
			end

			5'd6 : 
			begin
				err  = 0;
				res  = 5'd19;
			end

			5'd7 : 
			begin
				err  = 0;
				res  = 5'd11;
			end

			5'd8 : 
			begin
				err  = 0;
				res  = 5'd3;
			end

			5'd9 : 
			begin
				err  = 0;
				res  = 5'd29;
			end

			5'd10 : 
			begin
				err  = 0;
				res  = 5'd6;
			end

			5'd11 : 
			begin
				err  = 0;
				res  = 5'd27;
			end

			5'd12 : 
			begin
				err  = 0;
				res  = 5'd20;
			end

			5'd13 : 
			begin
				err  = 0;
				res  = 5'd8;
			end

			5'd14 : 
			begin
				err  = 0;
				res  = 5'd12;
			end

			5'd15 : 
			begin
				err  = 0;
				res  = 5'd23;
			end

			5'd16 : 
			begin
				err  = 0;
				res  = 5'd4;
			end

			5'd17 : 
			begin
				err  = 0;
				res  = 5'd10;
			end

			5'd18 : 
			begin
				err  = 0;
				res  = 5'd30;
			end

			5'd19 : 
			begin
				err  = 0;
				res  = 5'd17;
			end

			5'd20 : 
			begin
				err  = 0;
				res  = 5'd7;
			end

			5'd21 : 
			begin
				err  = 0;
				res  = 5'd22;
			end

			5'd22 : 
			begin
				err  = 0;
				res  = 5'd28;
			end

			5'd23 : 
			begin
				err  = 0;
				res  = 5'd26;
			end

			5'd24 : 
			begin
				err  = 0;
				res  = 5'd21;
			end

			5'd25 : 
			begin
				err  = 0;
				res  = 5'd25;
			end

			5'd26 : 
			begin
				err  = 0;
				res  = 5'd9;
			end

			5'd27 : 
			begin
				err  = 0;
				res  = 5'd16;
			end

			5'd28 : 
			begin
				err  = 0;
				res  = 5'd13;
			end

			5'd29 : 
			begin
				err  = 0;
				res  = 5'd14;
			end

			5'd30 : 
			begin
				err  = 0;
				res  = 5'd24;
			end

			5'd31 : 
			begin
				err  = 0;
				res  = 5'd15;
			end
		endcase
	end
endmodule
			
