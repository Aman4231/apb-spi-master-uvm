interface apb_if(input bit clock);
	bit PCLK;
	logic PRESET_n,PREADY,PWRITE,PENABLE,PSEL,PSLVERR;
	logic [2:0] PADDR;
	logic [7:0] PWDATA,PRDATA;

	assign PCLK = clock;

	clocking apb_drv_cb@(posedge PCLK);
		default input #1 output #1;
		output PRESET_n,PADDR,PWRITE,PENABLE,PSEL,PWDATA;
		input PSLVERR ,PREADY ,PRDATA;
	endclocking

	clocking apb_mon_cb@(posedge PCLK);
		default input #1 output #1;
		input PRESET_n,PADDR,PWRITE,PENABLE,PSEL,PWDATA,PSLVERR ,PREADY ,PRDATA;
	endclocking

	modport DRV_MP (clocking apb_drv_cb);
	modport MON_MP (clocking apb_mon_cb);

	
    // Check the master's obligations on the selected peripheral only.
    setup_to_access: assert property (@(posedge clock) disable iff (!PRESET_n)
        PSEL && !PENABLE |=> PSEL && PENABLE && $stable({PADDR,PWRITE})
                             && (!PWRITE || $stable(PWDATA)));
    hold_wait: assert property (@(posedge clock) disable iff (!PRESET_n)
        PSEL && PENABLE && !PREADY |=> PSEL && PENABLE && $stable({PADDR,PWRITE})
                                       && (!PWRITE || $stable(PWDATA)));
    end_access: assert property (@(posedge clock) disable iff (!PRESET_n)
        PSEL && PENABLE && PREADY |=> !PENABLE);
    // Local register map, separate from the APB protocol.
    reserved_error: assert property (@(posedge clock) disable iff (!PRESET_n)
        PSEL && PENABLE && PREADY && (PADDR inside {4,6,7}) |-> PSLVERR);
endinterface
