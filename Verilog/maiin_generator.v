
module maiin_generator(input clk,
		       input 	   synced,
		       output 	   data_out,
		       output reg  state =0,
		       output reg  flag_start=0,
		       input 	   ce_clk0,orig,flagst,
		       input [2:0] dips3
		       );
   
   parameter initial7bit = 7'b0000010;
   parameter initial15bit = {{13{1'b0}},{1{2'b10}}};
   parameter initial23bit = {{21{1'b0}},{1{2'b10}}};
   parameter initial31bit = {{29{1'b0}},{1{2'b10}}};
   parameter bits_on_air = 300;
   parameter headerlen = 40;
   
   reg [6:0] 		      prbs7=initial7bit;
   reg [14:0] 		      prbs15=initial15bit;
   reg [22:0] 		      prbs23=initial23bit;
   reg [30:0] 		      prbs31=initial31bit;
   reg [7:0] 		      counter=0;
   reg [39:0] 		      header={{20{1'b0}},{5{4'b1011}}};
   reg 			      tosend;
   
   integer 		      count=0;
   
   always@(posedge clk)
     if (flagst && (orig || ce_clk0) )
	  begin
	     if (state == 0 && flag_start == 0)
	       begin
		  tosend <= header[0];
		  header <= (header >> 1);
		  if (counter == (headerlen - 1))
		    begin
		       flag_start <= 1;
		       counter <= 0;
		       prbs7 <= initial7bit;
		       prbs15 <= initial15bit;
		       prbs23 <= initial23bit;
		       prbs31 <= initial31bit;
		    end
		  else
		    counter <= counter + 1;
	       end
	     else
	       begin
		  case(dips3)
		    0:
		      begin
			 prbs7 <= {prbs7[1] ^ prbs7[0],prbs7[6:1]};
			 tosend <= prbs7[0];
		      end
		    1:
		      begin
			 prbs15 <= {prbs15[1] ^ prbs15[0],prbs15[14:1]};
			 tosend <= prbs15[0];
		      end
		    2:
		      begin
			 prbs23 <= {prbs23[5] ^ prbs23[0],prbs23[22:1]};
			 tosend <= prbs23[0];
		      end
		    3:
		      begin
			 prbs31 <= {prbs31[3] ^ prbs31[0],prbs31[30:1]};
			 tosend <= prbs31[0];
		      end
		    default:
		      begin
			 prbs7 <= {prbs7[1] ^ prbs7[0],prbs7[6:1]};
			 tosend <= prbs7[0];
		      end
		  endcase
		  if (flag_start == 1)
		    if (count == bits_on_air)
		      begin
			 header <= {{20{1'b0}},{5{4'b1011}}};
		    flag_start <= 0;
		    count <= 0;
		 end	     
		    else
		      count <= count + 1;
	       end
 	  end // if (flagst && (orig || ce_clk0) )
   
   
   
   always@(*)
	if (synced == 0)
	  begin
	     state <= 0;
	  end
	else
	  begin
	     state <= 1;
	  end

   assign data_out = tosend;
   
endmodule // maiin_generator

