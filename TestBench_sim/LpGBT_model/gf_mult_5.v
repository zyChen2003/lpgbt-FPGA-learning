module gf_mult_5(op1, op2, res);

	input      [4:0] op1;
	input      [4:0] op2;
	output     [4:0] res;

	assign res[0] = (((((op1[4] & op2[4]) ^ (op1[1] & op2[4])) ^ (op1[2] & op2[3])) ^ (op1[3] & op2[2])) ^ (op1[4] & op2[1])) ^ (op1[0] & op2[0]);
	assign res[1] = ((((op1[1] & op2[0]) ^ (op1[0] & op2[1])) ^ (op1[4] & op2[2])) ^ (op1[3] & op2[3])) ^ (op1[2] & op2[4]);
	assign res[2] = (((((((((op1[2] & op2[0]) ^ (op1[1] & op2[1])) ^ (op1[4] & op2[1])) ^ (op1[0] & op2[2])) ^ (op1[3] & op2[2])) ^ (op1[2] & op2[3])) ^ (op1[4] & op2[3])) ^ (op1[1] & op2[4])) ^ (op1[3] & op2[4])) ^ (op1[4] & op2[4]);
	assign res[3] = (((((((op1[3] & op2[0]) ^ (op1[2] & op2[1])) ^ (op1[1] & op2[2])) ^ (op1[4] & op2[2])) ^ (op1[0] & op2[3])) ^ (op1[3] & op2[3])) ^ (op1[2] & op2[4])) ^ (op1[4] & op2[4]);
	assign res[4] = ((((((op1[4] & op2[0]) ^ (op1[3] & op2[1])) ^ (op1[2] & op2[2])) ^ (op1[1] & op2[3])) ^ (op1[4] & op2[3])) ^ (op1[0] & op2[4])) ^ (op1[3] & op2[4]);

endmodule
