module maiin(input clk0,clk90,clk180,clk270,
	     input 	       reset,
	     input 	       data_rcvd,
	     output 	       synched,
	     output reg [31:0] bert=32'hffffffff,
	     output [3:0]      led,
	     output reg [31:0] bits_counter=0,
	     output reg [31:0] err_accu=0,
	     output reg [39:0] eval_data_rcvd,
	     output reg        state=0,
	     output reg        nextstate, 
	     output 	       data_rcvd_synced,
	     output [1:0]      phase,
	     output reg [79:0] totalbrt=0,
	     output reg [31:0] num_brt=0,
	     output reg        overflow =0,
	     output reg [31:0] num_disconnect=0,
	     output [31:0]     bertorder,
	     input 	       ce_clk0,ce_clk90,ce_clk180,ce_clk270,orig,flagst,
	     input [2:0]       dips3
  
	     );
   

   wire 		      synchronizer;
   
   parameter headerlen = 40;
   parameter initial7bit = 7'b0000010;
   parameter initial15bit = {{13{1'b0}},{1{2'b10}}};
   parameter initial23bit = {{21{1'b0}},{1{2'b10}}};
   parameter initial31bit = {{29{1'b0}},{1{2'b10}}};
   parameter maximum_err=40000;
   parameter brt_order=100000; // 5e7 => 1sec@50MHz
   
  // reg 			      one1 = 1'b1;
   reg 			      flag_1stframe = 0;
   
   assign bertorder = brt_order;
  // reg 			      state=0 ;
 //  reg 			      nextstate;
   
   reg [6:0] 		      prbs7 = initial7bit;
   reg [14:0] 		      prbs15=initial15bit;
   reg [22:0] 		      prbs23=initial23bit;
   reg [30:0] 		      prbs31=initial31bit;
   reg 			      prbs_temp;
   wire [39:0] 		      header={{20{1'b0}},{5{4'b1011}}};
   
   top_v2 phal        (
		       .clk0(clk0), .clk90(clk90), .clk180(clk180), .clk270(clk270),
		       .rstin(reset), 
		       .datainx(data_rcvd),  
		       .outdata(data_rcvd_synced), 
		       .phase(phase),
		       .ce_clk0(ce_clk0),
		       .ce_clk90(ce_clk90),
		       .ce_clk180(ce_clk180),
		       .ce_clk270(ce_clk270),
		       .orig(orig),
		       .flagst(flagst)
		       );

   always @(posedge clk0)
     if (flagst && (orig || ce_clk0) )
       begin
	  if (nextstate == 1)
	    begin	      
	       case(dips3)
		 0:
		   begin
		      prbs7 <= {prbs7[1] ^ prbs7[0],prbs7[6:1]};
		      prbs_temp <= prbs7[0];
		   end
		 1:
		   begin
		      prbs15 <= {prbs15[1] ^ prbs15[0],prbs15[14:1]};
		      prbs_temp <= prbs15[0];
		   end
		 2:
		   begin
		      prbs23 <= {prbs23[5] ^ prbs23[0],prbs23[22:1]};
		      prbs_temp <= prbs23[0];
		   end
		 3:
		   begin
		      prbs31 <= {prbs31[3] ^ prbs31[0],prbs31[30:1]};
		      prbs_temp <= prbs31[0];
		   end
		 default:
		   begin
		      prbs7 <= {prbs7[1] ^ prbs7[0],prbs7[6:1]};
		      prbs_temp <= prbs7[0];
		   end
	       endcase
	       flag_1stframe <= 1;
	       
	       bits_counter <= bits_counter + 1;
	    end
	  else
	    begin
	       prbs7 <= initial7bit;
	       prbs15 <= initial15bit;
	       prbs23 <= initial23bit;
	       prbs31 <= initial31bit;
	       flag_1stframe <= 0;
	       err_accu <= 0;
	       if (state == 1)
		 num_disconnect <= num_disconnect + 1;
	       bert <= 32'hffffffff;
	       
	       bits_counter <= 0;
	    end // else: !if(state == 1)
	  
	  if (flag_1stframe == 1)
	    begin
	       if (prbs_temp ^ eval_data_rcvd[headerlen-1])
		 err_accu <= err_accu + 1;
	    end
	  
	  if (bits_counter > brt_order)
	    begin
	       totalbrt <= err_accu + totalbrt;
	       num_brt <= num_brt + 1;
	       bert <= err_accu;
	       err_accu <= 0;
	       bits_counter <= 0;
	       if (  (totalbrt > {{60{1'b1}},{20{1'b0}}}) || (num_brt > {{25{1'b1}},{7{1'b0}}})  )
		 overflow <= 1;
	       if (num_brt == 0)
		 num_disconnect <= 0;
	    end

       end // if (flagst && (orig || ce_clk0) )
   
   
   
	

   always@(*)
     begin
	case(state)
	  0: if (synchronizer == 1)
	    nextstate = 1;
	  else
	    nextstate = 0;
	  1: if (err_accu > maximum_err)
			nextstate = 0;
	  else
	    nextstate = 1;
	  default:
	    nextstate = 0;	  
	endcase // case (state)
     end // always@ (*)
   always @(posedge clk0)
     if (flagst && (orig || ce_clk0) )
       state <= nextstate;
   
   assign synched = state;  
   assign led[3:0] = {1'b0,dips3[2:0]};
   
   assign synchronizer = !(eval_data_rcvd ^ header)  ;   
   always @(posedge clk0)
     if (flagst && (orig || ce_clk0) )
       begin
	  eval_data_rcvd[headerlen-1:0] <= {data_rcvd_synced,eval_data_rcvd[headerlen-1:1]};
       end
  
endmodule // maiin

