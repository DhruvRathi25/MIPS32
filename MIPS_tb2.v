module MIPS_tb2;
reg clk1;
reg clk2;
integer k;

MIPS32 mips(clk1,clk2);

initial begin
    clk1=0;
    clk2=0;
end

always begin
    #5 clk1= ~clk1;
    #5 clk2=~clk2;
end

initial begin 
    for(k=0; k<32; k++)
    mips.Reg[k]=k;

    mips.Mem[0]=32'h28010078;  //ADDI R1,R0,120  
    mips.Mem[1]=32'h0ce77800;  //OR R7,R7,R7    DUMMY INSTRUCTION
    mips.Mem[2]=32'h20220000;  //LW R2,0(R1)
    mips.Mem[3]=32'h0ce77800;  //OR R7,R7,R7    DUMMY INSTRUCTION
    mips.Mem[4]=32'h2842002d;  //ADDI R2,R2,45
    mips.Mem[5]=32'h0ce77800;  //OR R7,R7,R7    DUMMY INSTRUCTION
    mips.Mem[6]=32'h24220001;  //SW R2,1(R1)
    mips.Mem[7]=32'hfc000000; //HALT
    mips.Mem[120]=85;

    mips.HALTED=0;
    mips.BRANCH_TAKEN=0;
    mips.PC=0;

    $monitor("mips.Mem[120]=%4d mips.Mem[121]=%4d", mips.Mem[120],mips.Mem[121]);
end

initial begin
    $dumpfile("MIPS32.vcd");
    $dumpvars(0,MIPS_tb2);
end
endmodule
