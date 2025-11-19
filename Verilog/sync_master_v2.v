//  File name :       sync_master_v2.v
//
//  Description :     Master phase aligner module for Virtex2 (2 bits)
`timescale 1 ps / 1ps

module sync_master_v2(
		      input 	   clk0,clk90,clk180,clk270,
		      input 	   datain, // data inputs
		      input 	   rst, // reset input
		      output [1:0] phase,
		      output reg   sdataout,
		      input 	   ce_clk0,ce_clk90,ce_clk180,ce_clk270,orig,flagst
  
		      );			// data out
    //output [1:0]     ctrlout, // ctrl outputs for cascade

   wire 			   aa0 ;
   wire 			   bb0 ;
   wire 			   cc0 ;
   wire 			   dd0 ;
   reg 				   usea ;
   reg 				   useb ;
   reg 				   usec ;
   reg 				   used ;
   reg 				   useaint ;
   reg 				   usebint ;
   reg 				   usecint ;
   reg 				   usedint ;
   reg [1:0] 			   ctrlint;
   wire  			   sdataa ;
   wire  			   sdatab ;
   wire  			   sdatac ;
   wire  			   sdatad ;
   wire [1:0] 			   az ;
   wire [1:0] 			   bz ;
   wire [1:0] 			   cz ;
   wire [1:0] 			   dz ;
   wire [1:0] 			   xaz ;
   wire [1:0] 			   xbz ;
   wire [1:0] 			   xcz ;
   wire [1:0] 			   xdz ;
   wire [1:0] 			   zaz ;
   wire [1:0] 			   zbz ;
   wire [1:0] 			   zcz ;
   wire [1:0] 			   zdz ;
   reg 				   aap, bbp, ccp, ddp, az2, bz2, cz2, dz2 ;
   reg 				   aan, bbn, ccn, ddn ;
   reg 				   pipe_ce0 ;
   //assign ctrlout =  ctrlint ;
   assign sdataa =  (aa0 && useaint) ;
   assign sdatab = (bb0 && usebint) ;
   assign sdatac = (cc0 && usecint) ;
   assign sdatad =  (dd0 && usedint) ;

SRL16E saa0(.D(az2), .CLK(clk0), .A0(ctrlint[0]), .A1(ctrlint[1]), .A2(1'b0), .A3(1'b0), .Q(aa0), .CE(flagst && (orig || ce_clk0)));
SRL16E sbb0(.D(bz2), .CLK(clk0), .A0(ctrlint[0]), .A1(ctrlint[1]), .A2(1'b0), .A3(1'b0), .Q(bb0), .CE(flagst && (orig || ce_clk0)));
SRL16E scc0(.D(cz2), .CLK(clk0), .A0(ctrlint[0]), .A1(ctrlint[1]), .A2(1'b0), .A3(1'b0), .Q(cc0), .CE(flagst && (orig || ce_clk0)));
SRL16E sdd0(.D(dz2), .CLK(clk0), .A0(ctrlint[0]), .A1(ctrlint[1]), .A2(1'b0), .A3(1'b0), .Q(dd0), .CE(flagst && (orig || ce_clk0)));


   always @ (posedge clk0 or posedge rst)
     begin
	if (rst) begin
	   ctrlint <= 2'b10 ;
	   useaint <= 1'b0 ; usebint <= 1'b0 ; usecint <= 1'b0 ; usedint <= 1'b0 ;
	   usea <= 1'b0 ; useb <= 1'b0 ; usec <= 1'b0 ; used <= 1'b0 ;
	   pipe_ce0 <= 1'b0 ; sdataout <= 1'b1 ;
	   aap <= 1'b0 ; bbp <= 1'b0 ; ccp <= 1'b0 ; ddp <= 1'b0 ;
	   aan <= 1'b0 ; bbn <= 1'b0 ; ccn <= 1'b0 ; ddn <= 1'b0 ;
	   az2 <= 1'b0 ; bz2 <= 1'b0 ; cz2 <= 1'b0 ; dz2 <= 1'b0 ;
	end
	else 
	  if (flagst && (orig || ce_clk0) )
	    begin
	       az2 <= az[1] ; bz2 <= bz[1] ; cz2 <= cz[1] ; dz2 <= dz[1] ;
	       aap <= (az ^ az[1]) & ~az[1] ;		// find positive edges
	       bbp <= (bz ^ bz[1]) & ~bz[1] ;
	       ccp <= (cz ^ cz[1]) & ~cz[1] ;
	       ddp <= (dz ^ dz[1]) & ~dz[1] ;
	       aan <= (az ^ az[1]) & az[1] ;		// find negative edges
	       bbn <= (bz ^ bz[1]) & bz[1] ;
	       ccn <= (cz ^ cz[1]) & cz[1] ;
	       ddn <= (dz ^ dz[1]) & dz[1] ;
	       usea <= (bbp & ~ccp & ~ddp & aap) | (bbn & ~ccn & ~ddn & aan) ;
	       useb <= (ccp & ~ddp & aap & bbp) | (ccn & ~ddn & aan & bbn) ;
	       usec <= (ddp & aap & bbp & ccp) | (ddn & aan & bbn & ccn) ;
	       used <= (aap & ~bbp & ~ccp & ~ddp) | (aan & ~bbn & ~ccn & ~ddn) ;
	       if (usea | useb | usec | used) begin
		  pipe_ce0 <= 1'b1 ;
		  useaint <= usea ;
		  usebint <= useb ;
		  usecint <= usec ;
		  usedint <= used ;
	       end
	       if (pipe_ce0)
		 sdataout <= sdataa | sdatab | sdatac | sdatad ;

	       if (usedint & usea)  			// 'd' going to 'a'
		 ctrlint <= ctrlint - 1 ;
	       else if (useaint & used)  		// 'a' going to 'd'
		 ctrlint <= ctrlint + 1 ;

	    end // if (flagst && (orig || ce_clk0) )	
     end // always @ (posedge clk0 or posedge rst)
   assign phase[1:0] = (usea) ? 2'b00 : (useb) ? 2'b01 :(usec) ? 2'b10 :  2'b11;
 

   // get all the samples into the same time domain

   FDCE ff_az0(.D(datain), .C(clk0), .CLR(rst), .Q(zaz[0]),  .CE(1'b1));
   FDCE ff_az1(.D(zaz[0]),     .C(clk0), .CLR(rst), .Q(zaz[1]),  .CE(1'b1));

   FDCE ff_bz0(.D(datain), .C(clk90), .CLR(rst), .Q(zbz[0]),  .CE(1'b1));
   FDCE ff_bz1(.D(zbz[0]),     .C(clk0), .CLR(rst), .Q(zbz[1]),  .CE(1'b1));

   FDCE ff_cz0(.D(datain), .C(clk180), .CLR(rst), .Q(zcz[0]),  .CE(1'b1));
   FDCE ff_cz1(.D(zcz[0]),     .C(clk0), .CLR(rst), .Q(zcz[1]),  .CE(1'b1));

   FDCE ff_dz0(.D(datain), .C(clk270), .CLR(rst), .Q(zdz[0]),  .CE(1'b1));
   FDCE ff_dz1(.D(zdz[0]),     .C(clk90), .CLR(rst), .Q(zdz[1]),  .CE(1'b1));

  
   FDCE ff_xaz0(.D(datain), .C(clk0), .CLR(rst), .Q(xaz[0]), .CE(ce_clk0) );
   FDCE ff_xaz1(.D(xaz[0]),     .C(clk0), .CLR(rst), .Q(xaz[1]), .CE(ce_clk0) );

   FDCE ff_xbz0(.D(datain), .C(clk180), .CLR(rst), .Q(xbz[0]), .CE(ce_clk90) );
   FDCE ff_xbz1(.D(xbz[0]),     .C(clk0), .CLR(rst), .Q(xbz[1]), .CE(ce_clk0) );

   FDCE ff_xcz0(.D(datain), .C(clk0), .CLR(rst), .Q(xcz[0]), .CE(ce_clk180) );
   FDCE ff_xcz1(.D(xcz[0]),     .C(clk0), .CLR(rst), .Q(xcz[1]), .CE(ce_clk0) );

   FDCE ff_xdz0(.D(datain), .C(clk180), .CLR(rst), .Q(xdz[0]), .CE(ce_clk270) );
   FDCE ff_xdz1(.D(xdz[0]),     .C(clk180), .CLR(rst), .Q(xdz[1]), .CE(ce_clk90) );


   assign az[1:0] = (orig) ? zaz[1:0] : xaz[1:0];
   assign bz[1:0] = (orig) ? zbz[1:0] : xbz[1:0];
   assign cz[1:0] = (orig) ? zcz[1:0] : xcz[1:0];
   assign dz[1:0] = (orig) ? zdz[1:0] : xdz[1:0];
endmodule
