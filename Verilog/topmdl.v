
module topmdl(	      input 	  xclk,
		      input 	   reset,
		      input [14:0] inn,
		      input [14:0] inp, 
		      output 	   dataout,
		      input [15:0] dips16in,
		      input [1:0]  dips2in,
		      input 	   dips1in,
		      input 	   datain_se,
		      output 	   u_btx,		     
		      output 	   u_itx,		     
		      input 	   datainp,datainn,
		      output 	   dataoutp,dataoutn
		      );
   // output u_bled, output u_iled, output [3:0] led, 
   wire [3:0] 				 l_binary;
   wire 				 synched;  	     
   wire 				 flag_start_tx;  
   wire 				 state_tx;   
   wire [31:0] 				 bits_counter_rx;   
   wire [31:0] 				 err_accu_rx;   
   wire [39:0] 				 eval_data_rcvd_rx;   
   wire 				 state_rx;   
   wire 				 nextstate_rx;   
   wire 				 data_rcvd_synced;  
   wire [31:0] 				 bert;	 
   wire [79:0] 				 totalbrt;   
   wire [31:0] 				 num_brt;   
   wire 				 overflow;   
   wire [31:0] 				 num_disconnect;   
   wire [31:0] 				 bertorder;  
   wire 				 clk0,clk90,clk180,clk270;   
   wire 				 ce_clk0,ce_clk90,ce_clk180,ce_clk270;  
   reg [2:0] 				 topstate = 0;   
   reg 					 flagst = 1'b0;  
   reg [2:0] 				 counttos = 1;   
   reg [15:0] 				 dips16 = {16{1'b1}};   
   reg [2:0] 				 dips3 = {3{1'b1}};
   reg 					 dips1 = 1'b1;
   reg 					 orig = 0;   
   reg [31:0] 				 ce_count=0;   
   reg [31:0] 				 ce_count90=0;   
   reg [31:0] 				 ce_count180=0;   
   reg [31:0] 				 ce_count270=0;   
   reg [31:0] 				 ce_counter=0;   
   reg [31:0] 				 countad=0;  
   reg [31:0] 				 ad_counter=1; //for a reason
   reg [2:0] 				 austate=0;  
   reg 					 eye=0;		     
   reg [7:0] 				 u_idata=0;   
   reg 					 u_istart=0;		     
   reg [7:0] 				 u_bdata=0;   
   reg 					 u_bstart=0;		      
   reg [2:0] 				 bustate=0; 
   reg [255:0] 				 upacket=0; //232 + 24c
   reg [13:0] 				 ub_counter=1;  
   reg [9:0] 				 upointer=0 ;
   reg [3:0] 				                    red_state=0;	      
   reg 					                    red_din=0;  
   wire 						    red_dout;   
   reg 							    red_read=0;	     
   reg 							    red_shift=0;   
   reg [56:0] 						    red_dna=0;
   reg [56:0] 						    red_xored=0;
   reg [7:0] 						    red_counter=0;
   wire 						    dataindiff,dataoutdiff;
   wire 						    datain;
   
   parameter red_hasher = 57'b01001111011111010100001_1010001100011101100010101011111000;
   parameter red_hxed   = 57'b11010110110110001110100_0110100110011111001010100011111111;
   
   
   parameter 	id_begin = 24'b01010101_11000101_00001101;
   always@(posedge clk0)
     begin
	case(topstate)
	  0:
	  begin
	     if (counttos != 0)
	       counttos <= counttos + 1;
	     else
	       topstate <= 1;
	  end
	  1:
	  begin	     
	     if (dips16 == {16{1'b1}}  ||  dips3 == {3{1'b1}} )
	       begin
		  dips16 <= {6'b000000,dips16in[9:0]};
		  dips3 <= {1'b0,dips2in};
		  dips1 <= dips1in;
	       end
	     else
	       begin
		  topstate <= 2;
	       end
	  end	
	  2:
	    begin
	       if (red_state == 6)
		 topstate <= 3;
	       orig <= !(dips16 && {16{1'b1}});	       
	       if(dips16 == 1 || dips16 == 0)
		 begin
		    ce_count <= 1;
		    ce_count90 <= 1;
		    ce_count180 <= 1;
		    ce_count270 <= 0;
		 end
	       else
		 begin
		    eye <= 1;
		    ce_count <= dips16+dips16+dips16+dips16 - 3;
		    ce_count90 <= dips16;
		    ce_count180 <= dips16+dips16 - 1;
		    ce_count270 <= dips16+dips16+dips16 - 1;
		 end // else: !if(dips16 == 1)    	     	 
	    end // if (topstate == 2)
	  3:
	  begin
	     flagst <= 1;
	     if (eye)
	       begin
		  topstate <= 4;
		  countad <= ce_count + 1;
	       end
	     else
	       topstate <= 6;
	  end
	  4:
	  begin
	     if ( (dips16 < 1000) && (countad[12]==0) )	       
	       countad <= (countad << 1); 
	     else
	       topstate <= 5;
	  end
	  5:
	    begin
	       if ( ad_counter == countad )
		 ad_counter <= 0;	 
	       else
		 ad_counter <= ad_counter + 1;
	    end
	  default :topstate <= 6;
	endcase // case (topstate)
     end // always@ (posedge clk0)

   always @(posedge clk0)
     begin
	case(bustate)
	  0:
	    begin
	       if ( ub_counter == 0 )
		 begin
		    ub_counter <= 1;
		    bustate <= 1;
		    upacket[23:0] <= id_begin;
		    upacket[55:24] <= bert;   //32
    		    upacket[87:56] <= num_disconnect; //32
     		    upacket[119:88] <= bertorder;  //32
		    upacket[151:120] <= num_brt; //32
    		    upacket[231:152] <= totalbrt; //80
		    upacket[247:232] <= dips16; //16
		    upacket[250:248] <= dips3; //3
		    upacket[251] <= overflow;//1
		    upacket[252] <= dips1; //1
		    upointer <= 0;
		 end
	       else 
   		 ub_counter <= ub_counter + 1; 
	    end // case: 0
	  1:
	    begin
	       if (ub_counter == 0)
		 begin
		    ub_counter <= 1;
		    bustate <= 2;
		 end
	       else
		 ub_counter <= ub_counter + 1;
	    end
	  2:
	    begin
	       u_bdata <= upacket[upointer +: 8];
	       bustate <= 3;
	    end
	  3:
	    begin
	       upointer <= upointer + 8;
	       u_bstart <= 1;
	       bustate <= 4;
	    end
	  4:
	    begin
	       bustate <= 5;
	    end
	  5:
	    begin
	       u_bstart <= 0;
	       if (upointer > 248)
		 bustate <= 0;
	       else
		 bustate <= 1;
	    end
	  default :bustate <= 0;
	endcase // case (bustate)
	
     end
   
   always @(posedge clk0)
     begin	
	case(austate)
	  0:
	    begin
	       if ( (topstate == 5) && (ad_counter == 0) )
		    austate <= 1;		    	       
	    end
	  1:
	    begin
	       u_idata <= {2'b00,l_binary,2'b00};
	       austate <= 2;
	    end
	  2:
	    begin
	       u_istart <= 1;
	       austate <= 3;
	    end
	  3:
	    begin
	       austate <= 4;
	    end
	  4:
	    begin
	       austate <= 0;
	       u_istart <= 0;
	    end
	  default :austate <= 0;
	endcase // case (austate)	 
     end // always @ (posedge clk0)
   
   tx eyetx (
	     .clk(clk0), 
	     .TxD_start(u_istart), 
	     .TxD_data(u_idata), 
	     .TxD(u_itx), 
	     .TxD_busy()
	     );
   tx brtx (
	    .clk(clk0), 
	    .TxD_start(u_bstart), 
	    .TxD_data(u_bdata), 
	    .TxD(u_btx), 
	    .TxD_busy()
	    );
    ad atd (
    .clk(clk0), 
    .inp(inp), 
    .inn(inn), 
    .l_binary(l_binary)
    );
   always@(posedge clk0)
     begin
	if (ce_counter == ce_count)
	  ce_counter <= 0;
	else
	  ce_counter <= ce_counter + 1;
     end
   
   assign ce_clk0   = !(ce_counter ^ {32{1'b0}}  ); /////why 8 ?
   assign ce_clk90  = !(ce_counter ^ ce_count90 );
   assign ce_clk180 = !(ce_counter ^ ce_count180);
   assign ce_clk270 = !(ce_counter ^ ce_count270);
   
   /*  IBUFDS #(
      .IOSTANDARD("DEFAULT")     // Specify the input I/O standard
   ) IBUFDS_inst (
      .O(datain),  // Buffer output
      .I(datainp),  // Diff_p buffer input (connect directly to top-level port)
      .IB(datainn) // Diff_n buffer input (connect directly to top-level port)
   );*/
   /* OBUFDS #(
      .IOSTANDARD("DEFAULT") // Specify the output I/O standard
   ) OBUFDS_inst (
      .O(dataoutp),     // Diff_p output (connect directly to top-level port)
      .OB(dataoutn),   // Diff_n output (connect directly to top-level port)
      .I(dataout)      // Buffer input 
   );*/
  
   maiin_generator bit_generator(
				 .clk(clk0), 
				 .synced(synched), 
				 .data_out(dataout),
				 .flag_start(flag_start_tx),
				 .state(state_tx),
				 .ce_clk0(ce_clk0),
				 .orig(orig),
				 .flagst(flagst),
				 .dips3(dips3)
				 );
   maiin Reciever (
		   .clk0(clk0), .clk90(clk90), .clk180(clk180), .clk270(clk270), 
		   .data_rcvd(datain), 
		   .synched(synched),
		   .bert(bert),
		   .led(),
		   .bits_counter(bits_counter_rx), 
		   .err_accu(err_accu_rx), 
		   .eval_data_rcvd(eval_data_rcvd_rx), 
		   .state(state_rx), 
		   .nextstate(nextstate_rx),
		   .reset(reset),
		   .data_rcvd_synced(data_rcvd_synced),
		   .phase(),
			.totalbrt(totalbrt), 
			.num_brt(num_brt), 
			.overflow(overflow), 
			.num_disconnect(num_disconnect), 
			.bertorder(bertorder),
		   .ce_clk0(ce_clk0),
		   .ce_clk90(ce_clk90),
		   .ce_clk180(ce_clk180),
		   .ce_clk270(ce_clk270),
		   .orig(orig),
		   .flagst(flagst),
		   .dips3(dips3)
						 );
   mdcm cdcm (
		       .CLK_IN1(xclk),        
		       .CLK_OUT1(clk0),    
		       .CLK_OUT2(clk90),     
		       .CLK_OUT3(clk180),    
		       .CLK_OUT4(clk270),     
		       .RESET(reset));
   
 
   always@(posedge clk0)
     begin
	case(red_state)
	  0:
	    begin
	       red_read <= 1;
	       red_state <= 1;
	    end
	  1:
	    begin
	       red_read <= 0;
	       red_state <= 2;
	    end
	  2:
	    begin
	       red_shift <= 1;
	       red_state <= 3;
	       red_dna[0] <= red_dout;
	    end
	  3:
	    begin
	       if (red_counter < 56)
		 begin
		    red_dna[56:0] <= {red_dna[55:0],red_dout};
		    red_counter <= red_counter + 1;
		 end
	       else
		 red_state <= 4;
	    end
	  4:
	    begin
	       red_xored <= red_hasher ^ red_dna;
	       red_state <= 5;
	       red_shift <= 0;
	    end
	  5:
	    begin
	       if (red_xored == red_hxed)
		 red_state <= 6;
	       else
		 red_state <= 7;
	    end
	  6:
	    begin	       
	    end
	  7:
	    begin	             
	    end
	  8:
	    begin
	    end
	  default:red_state <= 8;
	endcase // case (state)
	
     end // always@ (posedge clk)
   DNA_PORT DNA_PORT_inst (
			   .DOUT(red_dout),   // 1-bit output: DNA output data
			   .CLK(clk0),     // 1-bit input: Clock input
			   .DIN(red_din),     // 1-bit input: User data input pin
			   .READ(red_read),   // 1-bit input: Active high load DNA, active low read input
			   .SHIFT(red_shift)  // 1-bit input: Active high shift enable input
			   );

   IBUFDS IBUFDS_inst (
			   .O(dataindiff),  // Buffer output
			   .I(datainp),  // Diff_p buffer input (connect directly to top-level port)
			   .IB(datainn) // Diff_n buffer input (connect directly to top-level port)
			   );
   OBUFDS OBUFDS_inst (
			   .O(dataoutp),     // Diff_p output (connect directly to top-level port)
			   .OB(dataoutn),   // Diff_n output (connect directly to top-level port)
			   .I(dataoutdiff)      // Buffer input 
			   );
   assign dataoutdiff = dataout;
   assign datain = dips1 ? dataindiff : datain_se;
   
    
   /*	  cDCM cdcm (
    .U1_CLKIN_IN(xclk), 
    .U1_RST_IN(reset), 
    .U1_CLK2X_OUT(), 
    .U1_CLKIN_IBUFG_OUT(), 
    .U2_CLK0_OUT(clk0), 
    .U2_CLK90_OUT(clk90), 
    .U2_CLK180_OUT(clk180), 
    .U2_CLK270_OUT(clk270), 
    .U2_LOCKED_OUT()
    );*/
  /* mydcm ddcm (
	       .CLKIN_IN(clk), 
	       .RST_IN(reset), 
	       .CLK0_OUT(clk0), 
	       .CLK90_OUT(clk90), 
	       .CLK180_OUT(clk180), 
	       .CLK270_OUT(clk270), 
	       .LOCKED_OUT()
	       );*/
 /*  wire [35:0] 		    control;
   mila myila (
			  .CONTROL(control), // INOUT BUS [35:0]
			  .CLK(clk0), // IN
			  .DATA({totalbrt,num_disconnect,overflow,bertorder,num_brt,bert,dataout,data_rcvd_synced,synched}), // IN BUS [189:0]
			  .TRIG0((ce_clk0 && flagst)) // IN BUS [0:0]
			  );
   
   chipcnt myicon(
		    .CONTROL0(control) // INOUT BUS [35:0]
		    );*/
endmodule // topmdl

