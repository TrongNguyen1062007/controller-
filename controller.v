`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/02/2026 02:05:30 PM
// Design Name: 
// Module Name: controller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module controller
(//  zero thì dùng dây trung gian của khối top_cpu để nối với alu lấy tín hiệu zero tu alu sang 
input rst,clk,zero ,input[2:0]opcode, 
output reg sel, rd, ld_ir, halt, inc_pc, ld_ac, ld_pc, wr, data_e );
 localparam INST_ADDR  = 3'b000;
    localparam INST_FETCH = 3'b001;
    localparam INST_LOAD  = 3'b010;
    localparam IDLE       = 3'b011;
    localparam OP_ADDR    = 3'b100;
    localparam OP_FETCH   = 3'b101;
    localparam ALU_OP     = 3'b110;
    localparam STORE      = 3'b111;
    
   wire HALT,SKZ,JMP,STO,ADD,XOR,AND,LDA,alu_op; 
  reg [2:0] current_state, next_state;
   assign HALT=(opcode==3'b000 ); 
   assign SKZ=(opcode==3'b001); 
   assign JMP=(opcode==3'b111); 
   assign STO=(opcode==3'b110); 
   assign ADD=(opcode==3'b010); 
   assign XOR=(opcode==3'b100); 
   assign AND=(opcode==3'b011); 
   assign LDA=(opcode==3'b101); 
   assign alu_op=(AND||ADD||XOR||LDA); 
   
  
    always@(posedge clk)
    begin 
 if(rst==1'b1)  current_state<= INST_ADDR; 
 else current_state <= next_state; 
    end 
    
  always @(*) begin
        case (current_state)
            INST_ADDR:  next_state = INST_FETCH;
            INST_FETCH: next_state = INST_LOAD;
            INST_LOAD:  next_state = IDLE;
            IDLE:       next_state = OP_ADDR;
            OP_ADDR:    next_state = OP_FETCH;
            OP_FETCH:   next_state = ALU_OP;
            ALU_OP:     next_state = STORE;
            STORE:      next_state = INST_ADDR;
            default:    next_state = INST_ADDR;
        endcase
    end
    
 
   
    
    always @(*) begin
    {sel, rd, ld_ir, halt, inc_pc, ld_ac, ld_pc, wr, data_e }=9'b0; 
    case (current_state)
            INST_ADDR: begin
                sel = 1; 
            end
            
            INST_FETCH: begin
                sel = 1;
                rd = 1;
            end
            
            INST_LOAD: begin
                sel = 1;
                rd = 1;
                ld_ir = 1;
            end
            
            IDLE: begin
                sel = 1;
                rd = 1;
                ld_ir = 1;
            end
            
            OP_ADDR: begin
              
                inc_pc = 1;
                 halt = HALT ;
            end
            
            OP_FETCH: begin
            
                
                 rd =alu_op ;
            end
            
            ALU_OP: begin
            
               rd =alu_op ;
                 inc_pc = SKZ&&zero; 
                ld_pc = JMP;
                data_e =STO; 
            end
            
            STORE: begin
               rd= alu_op; 
               ld_ac=alu_op;
               ld_pc=JMP; 
               wr=STO; 
               data_e=STO; 
              end
             
         
        endcase
    end
    
    
   
    
    
    
    
    
    
    
endmodule
