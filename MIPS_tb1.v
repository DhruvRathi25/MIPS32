module MIPS_tb1;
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

    mips.Mem[0]=32'h2801000a;  //ADDI R1,R0,10  R1= R0(0) + 10
    mips.Mem[1]=32'h28020014;  //ADDI R2,R0,10  R2= R0(0) + 20
    mips.Mem[2]=32'h28030019;  //ADDI R3,R0,25  R3= R0(0) + 25
    mips.Mem[3]=32'h0ce77800;  //OR R7,R7,R7    DUMMY INSTRUCTION
    mips.Mem[4]=32'h0ce77800;  //OR R7,R7,R7    DUMMY INSTRUCTION
    mips.Mem[5]=32'h00222000;  //ADD R4,R1,R2
    mips.Mem[6]=32'h0ce77800;  //OR R7,R7,R7    DUMMY INSTRUCTION
    mips.Mem[7]=32'h00832800; //ADD R5,R4,R3
    //mips.Mem[8]=32'hfc000000; //HALT

    mips.HALTED=0;
    mips.BRANCH_TAKEN=0;
    mips.PC=0;

    $monitor("mips.Reg[0]=%2d mips.Reg[1]=%2d mips.Reg[2]=%2d mips.Reg[3]=%2d mips.Reg[4]=%2d mips.Reg[5]=%2d", mips.Reg[0],mips.Reg[1],mips.Reg[2],mips.Reg[3],mips.Reg[4],mips.Reg[5]);
end

initial begin
    $dumpfile("MIPS32.vcd");
    $dumpvars(0,MIPS_tb1);
    #1000 $finish;
end


    

endmodule

