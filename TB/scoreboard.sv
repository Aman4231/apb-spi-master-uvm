class scoreboard extends uvm_scoreboard;
	`uvm_component_utils(scoreboard)

	uvm_tlm_analysis_fifo #(apb_trans) apb2sb;
	uvm_tlm_analysis_fifo #(spi_trans) spi2sb;
	
	apb_trans apb_xtn;
	spi_trans spi_xtn;

	apb_trans apb_xtn_cov;
	spi_trans spi_xtn_cov;

	//cover group of apb 

	covergroup apb_covergroup;
		option.per_instance = 1;
		Reset:coverpoint apb_xtn_cov.PRESET_n { bins rst = {0,1};}
		Address:coverpoint apb_xtn_cov.PADDR { bins addr[] = {0,1,2,3,5};}
		Selx:coverpoint apb_xtn_cov.PSEL {bins sel = {0,1};}
		Enable:coverpoint apb_xtn_cov.PENABLE {bins en = {0,1};}
		Write:coverpoint apb_xtn_cov.PWRITE {bins wr[] = {0,1};}
		Ready:coverpoint apb_xtn_cov.PREADY {bins rdy = {0,1};} 
		Error:coverpoint apb_xtn_cov.PSLVERR {bins err = {0,1};}
		Wdata:coverpoint apb_xtn_cov.PWDATA { bins wdata_low = {[8'h00 : 8'h7f]};
							bins wdata_high = {[8'h80 : 8'hff]};}
		Rdata:coverpoint apb_xtn_cov.PRDATA { bins rdata_low = {[8'h00 : 8'h7f]};
							bins rdata_high = {[8'h80 : 8'hff]};}
		Selx_Enable:cross Selx,Enable;
		Selx_Enable_Ready:cross Selx,Enable,Ready;
	endgroup

	covergroup spi_covergroup;
		option.per_instance = 1;
		Slave_Select:coverpoint spi_xtn_cov.ss { bins sls = {0,1};}
		miso_data:coverpoint spi_xtn_cov.miso { bins miso_low = {[8'h00 : 8'h7f]};
							bins miso_high = {[8'h80 : 8'hff]};}
		mosi_data:coverpoint spi_xtn_cov.mosi { bins mosi_low = {[8'h00 : 8'h7f]};
							bins mosi_high = {[8'h80 : 8'hff]};}
	endgroup

	
	
	function new(string name = "scoreboard" ,uvm_component parent);
		super.new(name,parent);
		apb2sb = new("apb2sb",this);
		spi2sb = new("spi2sb",this);
		apb_covergroup=new();
		spi_covergroup=new();
	endfunction

    // Match accepted data-register accesses in order, independently of
    // which analysis FIFO produces its transaction first.
    logic [7:0] tx_data[$], rx_data[$], observed_tx[$], observed_rx[$];
    int tx_checks, rx_checks;
    function void compare_pending();
        logic [7:0] expected, actual;
        while (tx_data.size() && observed_tx.size()) begin
            expected = tx_data.pop_front();
            actual = observed_tx.pop_front();
            tx_checks++;
            if ($isunknown({expected,actual}) || expected !== actual)
                `uvm_error("MOSI",$sformatf("Expected %h got %h",expected,actual))
        end
        while (rx_data.size() && observed_rx.size()) begin
            expected = observed_rx.pop_front();
            actual = rx_data.pop_front();
            rx_checks++;
            if ($isunknown({expected,actual}) || expected !== actual)
                `uvm_error("MISO",$sformatf("Expected %h got %h",expected,actual))
        end
    endfunction

    task run_phase(uvm_phase phase);
        fork
            forever begin
                apb2sb.get(apb_xtn);
                apb_xtn_cov = apb_xtn;
                apb_covergroup.sample();
                if (apb_xtn.PRESET_n && apb_xtn.PSEL && apb_xtn.PENABLE &&
                    apb_xtn.PREADY && !apb_xtn.PSLVERR && apb_xtn.PADDR == 5) begin
                    if (apb_xtn.PWRITE) tx_data.push_back(apb_xtn.PWDATA);
                    else rx_data.push_back(apb_xtn.PRDATA);
                    compare_pending();
                end
            end
            forever begin
                spi2sb.get(spi_xtn);
                spi_xtn_cov = spi_xtn;
                spi_covergroup.sample();
                observed_tx.push_back(spi_xtn.mosi);
                observed_rx.push_back(spi_xtn.miso);
                compare_pending();
            end
        join
    endtask

    function void check_phase(uvm_phase phase);
        super.check_phase(phase);
        `uvm_info("CHECKS",$sformatf("MOSI=%0d MISO=%0d",tx_checks,rx_checks),UVM_NONE)
        if (tx_checks!=5 || rx_checks!=5 || tx_data.size() || observed_tx.size() || rx_data.size() ||
            apb2sb.used() || spi2sb.used())
            `uvm_error("INCOMPLETE","Missing transfer or unmatched APB/SPI transaction")
        if (observed_rx.size())
            `uvm_error("UNREAD","SPI receive bytes not read by the APB sequence")
    endfunction
endclass
