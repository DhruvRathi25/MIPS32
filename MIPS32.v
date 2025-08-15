module MIPS32(clk1,clk2);
    input clk1;
    input clk2;
    //IF_ID REGISTERS
    reg[31:0] PC;
    reg[31:0] IF_ID_IR;
    reg[31:0] IF_ID_NPC;

    //ID_EX REGISTERS
    reg[31:0] ID_EX_IR;
    reg[31:0] ID_EX_NPC;
    reg[31:0] ID_EX_A;
    reg[31:0] ID_EX_B;
    reg[31:0] ID_EX_IMM;

    
    reg[2:0] ID_EX_type;
    reg[2:0] EX_MEM_type;    
    reg[2:0] MEM_WB_type;

    //EX_MEM REGISTERS
    reg[31:0] EX_MEM_IR;
    reg[31:0] EX_MEM_ALUout;
    reg[31:0] EX_MEM_B;
    reg cond;

    //MEM_WB REGISTERS
    reg[31:0] MEM_WB_IR;
    reg[31:0] MEM_WB_ALUout;
    reg[31:0] MEM_WB_LMD;

    //REGISTER BANK
    reg[31:0] Reg[0:31];

    //MEMORY
    reg[31:0] Mem[0:1023];

    //OPCODES
    parameter ADD =6'b000000;
    parameter SUB =6'b000001;
    parameter AND =6'b000010;
    parameter OR =6'b000011;
    parameter SLT =6'b000100;
    parameter MUL =6'b000101;
    parameter HLT =6'b111111;
    parameter LW =6'b001000;
    parameter ST =6'b001001;
    parameter ADDI =6'b001010;
    parameter SUBI =6'b001011;
    parameter SLTI =6'b001100;
    parameter BNEQZ =6'b001101;
    parameter BEQZ =6'b001111;

    parameter RR_ALU=3'b000;
    parameter RM_ALU=3'b001;
    parameter LOAD=3'b010;
    parameter STORE=3'b011;
    parameter BRANCH=3'b100;
    parameter HALT=3'b101;
    
    reg HALTED;
    reg BRANCH_TAKEN;

    //IF STAGE
    always@(posedge clk1) 
        if(HALTED==0) begin
            if((EX_MEM_IR[31:26]==BEQZ &&cond==1) || (EX_MEM_IR[31:26]==BNEQZ && cond==0)) begin
                IF_ID_IR<= Mem[EX_MEM_ALUout];
                BRANCH_TAKEN<=1'b1;
                IF_ID_NPC<=EX_MEM_ALUout +1;
                PC<=EX_MEM_ALUout +1;
            end
            else begin
                IF_ID_IR<= Mem[PC];
                IF_ID_NPC<= PC+1;
                PC<=PC+1;
            end
        end

    //ID STAGE
    always@(posedge clk2) 
        if(HALTED==0) begin
            if(IF_ID_IR[25:21]== 5'b00000) ID_EX_A<=0;
            else ID_EX_A<= Reg[IF_ID_IR[25:21]]; //rs

            if(IF_ID_IR[20:16]== 5'b00000) ID_EX_B<=0;
            else ID_EX_B<= Reg[IF_ID_IR[20:16]]; //rt

            ID_EX_NPC<= IF_ID_NPC;
            ID_EX_IR<=IF_ID_IR;
            ID_EX_IMM<= {{16{IF_ID_IR[15]}},IF_ID_IR[15:0]};

            case(IF_ID_IR[31:26]) 
            ADD, SUB, AND, OR, SLT, MUL: ID_EX_type<=RR_ALU;
            ADDI, SUBI, SLTI: ID_EX_type<=RM_ALU;
            LW: ID_EX_type<=LOAD;
            ST: ID_EX_type<=STORE;
            BEQZ, BNEQZ: ID_EX_type<=BRANCH;
            HLT: ID_EX_type<=HALT;
            default: ID_EX_type<=HALT;
            endcase
        end

        //EX STAGE
        always@(posedge clk1) 
        if(HALTED==0) begin
            EX_MEM_type<= ID_EX_type;
            EX_MEM_IR<= ID_EX_IR;
            BRANCH_TAKEN<=0;

            case(ID_EX_type) 
            RR_ALU: begin
                case(ID_EX_IR[31:26])
                ADD: EX_MEM_ALUout<= ID_EX_A+ ID_EX_B;
                SUB: EX_MEM_ALUout<= ID_EX_A- ID_EX_B;
                AND: EX_MEM_ALUout<= ID_EX_A& ID_EX_B;
                OR: EX_MEM_ALUout<= ID_EX_A| ID_EX_B;
                SLT: EX_MEM_ALUout<= ID_EX_A< ID_EX_B;
                MUL: EX_MEM_ALUout<= ID_EX_A* ID_EX_B;
                default: EX_MEM_ALUout<=32'hxxxxxxxx;
                endcase
            end
            RM_ALU: begin
                case(ID_EX_IR[31:26])
                ADDI: EX_MEM_ALUout<= ID_EX_A + ID_EX_IMM;
                SUBI: EX_MEM_ALUout<= ID_EX_A - ID_EX_IMM;
                SLTI: EX_MEM_ALUout<= ID_EX_A < ID_EX_IMM;
                default: EX_MEM_ALUout<=32'hxxxxxxxx;
                endcase
            end
            LOAD, STORE: begin
                EX_MEM_ALUout<=ID_EX_A + ID_EX_IMM;
                EX_MEM_B<= ID_EX_B;
            end
            BRANCH: begin
                EX_MEM_ALUout<=ID_EX_NPC + ID_EX_IMM;
                cond<= (ID_EX_A==0);
            end
            endcase
        end

        //MEM STAGE
        always@(posedge clk2)
        if(HALTED==0) begin
            MEM_WB_IR<=EX_MEM_IR;
            MEM_WB_type<=EX_MEM_type;

            case(EX_MEM_type) 
            RR_ALU, RM_ALU: MEM_WB_ALUout<= EX_MEM_ALUout;
            LOAD: MEM_WB_LMD<=Mem[EX_MEM_ALUout];
            STORE: if(BRANCH_TAKEN==0) Mem[EX_MEM_ALUout]<= EX_MEM_B;
            endcase
        end

        //WB STAGE
        always@(posedge clk1)
        begin
            if(BRANCH_TAKEN==0)
            case(MEM_WB_type)
            RR_ALU: Reg[MEM_WB_IR[15:11]]<= MEM_WB_ALUout;
            RM_ALU: Reg[MEM_WB_IR[20:16]]<= MEM_WB_ALUout;
            LOAD: Reg[MEM_WB_IR[20:16]]<= MEM_WB_LMD;
            HALT: HALTED<= 1'b1;
            endcase
        end
endmodule