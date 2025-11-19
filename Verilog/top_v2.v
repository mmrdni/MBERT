//  File name :       top_v2.v
//
//  Description :     Generic top level file to use phase aligner modules in a Virtex2
// 			Uses one DCM to generate two 90 degree phased clocks
// 			Works at up to 210 Mhz in a -5 .
`timescale 1 ps / 1ps

module top_v2(
	      input 	   clk0,clk90,clk180,clk270, // clock input
	      input 	   rstin, // reset input
	      input 	   datainx, // input data
	      output 	   locked, // locked output (for simulator)
	      output reg   outdata,
	      output [1:0] phase,
	      input 	   ce_clk0,ce_clk90,ce_clk180,ce_clk270,orig,flagst
	      
	    
	      ); 			// output data

   wire 		   outdataint ;

  // DCM dcm_0(.CLKIN(clkint), .CLKFB(clk), .RST(0), .CLK0(clkdcm), .CLK90(clk90dcm), .LOCKED(locked));


   //IBUFG ibufg1(.I(clkin), .O(clkint));

   //BUFG bufg1(.I(clkdcm), .O(clk));

//   BUFG bufg2(.I(clk90dcm), .O(clk90));

   sync_master_v2 master(.datain(datainx), .rst(rstin), .clk0(clk0), .clk90(clk90),
			 .clk180(clk180), .clk270(clk270),
			 .phase(phase), .sdataout(outdataint),
			 .ce_clk0(ce_clk0),
			 .ce_clk90(ce_clk90),
			 .ce_clk180(ce_clk180),
			 .ce_clk270(ce_clk270),
			 .orig(orig),
			 .flagst(flagst)
			
			 );

   always @ (posedge clk0 or posedge rstin)
       begin
	  if (rstin)
	    outdata <= 1'b0 ;
	  else
	     if (flagst && (orig || ce_clk0) )
	       outdata <= outdataint ;
       end
endmodule


