module gf_mult_4(op1, op2, res);

	input      [3:0] op1;
	input      [3:0] op2;
	output     [3:0] res;

	assign res[0] = (op1[1] & op2[3]) ^ (op1[2] & op2[2]) ^ (op1[3] & op2[1]) ^ (op1[0] & op2[0]);
	assign res[1] = (op1[1] & op2[0]) ^ (op1[0] & op2[1]) ^ (op1[3] & op2[1]) ^ (op1[2] & op2[2]) ^ (op1[3] & op2[2]) ^ (op1[1] & op2[3]) ^ (op1[2] & op2[3]);
	assign res[2] = (op1[2] & op2[0]) ^ (op1[1] & op2[1]) ^ (op1[0] & op2[2]) ^ (op1[3] & op2[2]) ^ (op1[2] & op2[3]) ^ (op1[3] & op2[3]);
	assign res[3] = (op1[3] & op2[0]) ^ (op1[2] & op2[1]) ^ (op1[1] & op2[2]) ^ (op1[0] & op2[3]) ^ (op1[3] & op2[3]);

endmodule
