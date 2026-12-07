`ifndef SLV_MEM_SV
`define SLV_MEM_SV

class slv_mem extends uvm_object;
    `uvm_object_utils(slv_mem)

    protected bit [7:0] memory [bit [ADDR_WIDTH-1:0]];

    function new (string name = "slv_mem");
        super.new(name);
    endfunction

    protected function bit [7:0] read_byte (bit [ADDR_WIDTH-1:0] address);
        if (!memory.exists(address)) begin
            memory[address] = 8'($urandom());
        end

        return memory[address];
    endfunction

    protected function void write_byte (bit [ADDR_WIDTH-1:0] address, bit [7:0] data);
        memory[address] = data;
    endfunction

    function bit [DATA_WIDTH-1:0] read_word (bit [ADDR_WIDTH-1:0] addr);
        bit [ADDR_WIDTH-1:0] aligned_addr = addr & ~ADDR_WIDTH'(STRB_WIDTH-1);
        bit [DATA_WIDTH-1:0] rdata = '0;

        for (int i = 0; i < STRB_WIDTH; i++) begin
            rdata[i*8 +: 8] = read_byte(aligned_addr+i);
        end

        return rdata;
    endfunction

    function void write_word (bit [ADDR_WIDTH-1:0] addr, bit [DATA_WIDTH-1:0] data, bit [STRB_WIDTH-1:0] strb);
        bit [ADDR_WIDTH-1:0] aligned_addr = addr & ~ADDR_WIDTH'(STRB_WIDTH-1);

        for (int i = 0; i < STRB_WIDTH; i++) begin
            if (strb[i]) begin
                write_byte(aligned_addr+i, data[i*8 +: 8]);
            end
        end
    endfunction
endclass

`endif
