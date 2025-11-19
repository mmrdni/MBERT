
module ad(input clk,
	  input [14:0] 	   inp,
	  input [14:0] 	   inn,
	  output reg [3:0] l_binary	  
	  );
   wire [14:0] 		   des;  
   reg [14:0] 		   temp1,temp2;
   
   IBUFDS ipn0 (.O(des[0]   ),.I(inp[0]),.IB(inn[0]));
   IBUFDS ipn1 (.O(des[1]),.I(inp[1]),.IB(inn[1]));
   IBUFDS ipn2 (.O(des[2]),.I(inp[2]),.IB(inn[2]));
   IBUFDS ipn3 (.O(des[3]),.I(inp[3]),.IB(inn[3]));
   IBUFDS ipn4 (.O(des[4]),.I(inp[4]),.IB(inn[4]));
   IBUFDS ipn5 (.O(des[5]),.I(inp[5]),.IB(inn[5]));
   IBUFDS ipn6 (.O(des[6]),.I(inp[6]),.IB(inn[6]));
   IBUFDS ipn7 (.O(des[7]),.I(inp[7]),.IB(inn[7]));
   IBUFDS ipn8 (.O(des[8]),.I(inp[8]),.IB(inn[8]));
   IBUFDS ipn9 (.O(des[9]),.I(inp[9]),.IB(inn[9]));
   IBUFDS ipn10 (.O(des[10]),.I(inp[10]),.IB(inn[10]));
   IBUFDS ipn11 (.O(des[11]),.I(inp[11]),.IB(inn[11]));
   IBUFDS ipn12 (.O(des[12]),.I(inp[12]),.IB(inn[12]));
   IBUFDS ipn13 (.O(des[13]),.I(inp[13]),.IB(inn[13]));
   IBUFDS ipn14 (.O(des[14]),.I(inp[14]),.IB(inn[14]));

   always@(posedge clk)
     begin

	temp1 <= des;
	temp2 <= temp1;
	casex(temp2)
	  16'bxxxxxxxxxxxxxx0:	   l_binary <= 4'b0000;
 	  16'bxxxxxxxxxxxxx01:	   l_binary <= 4'b0001;
 	  16'bxxxxxxxxxxxx01x:	   l_binary <= 4'b0010;
 	  16'bxxxxxxxxxxx01xx:	   l_binary <= 4'b0011;
 	  16'bxxxxxxxxxx01xxx:	   l_binary <= 4'b0100;
 	  16'bxxxxxxxxx01xxxx:	   l_binary <= 4'b0101;
 	  16'bxxxxxxxx01xxxxx:	   l_binary <= 4'b0110;
 	  16'bxxxxxxx01xxxxxx:	   l_binary <= 4'b0111;
 	  16'bxxxxxx01xxxxxxx:	   l_binary <= 4'b1000;
 	  16'bxxxxx01xxxxxxxx:	   l_binary <= 4'b1001;
 	  16'bxxxx01xxxxxxxxx:	   l_binary <= 4'b1010;
 	  16'bxxx01xxxxxxxxxx:	   l_binary <= 4'b1011;
 	  16'bxx01xxxxxxxxxxx:	   l_binary <= 4'b1100;
 	  16'bx01xxxxxxxxxxxx:	   l_binary <= 4'b1101;
 	  16'b01xxxxxxxxxxxxx:	   l_binary <= 4'b1110;
 	  16'b1xxxxxxxxxxxxxx:	   l_binary <= 4'b1111;
	  default: l_binary <= 4'b0000;
	endcase   
	
     end // always@ (posedge clk)
   
endmodule // phs
