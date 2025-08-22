module attention_top #(
    parameter N = 4,
    parameter WIDTH = 8,
    parameter OUTW = 32
)(
    input  wire clk,
    input  wire rst,
    input  wire start,
    input  wire signed [WIDTH-1:0] Q [0:N-1],
    input  wire signed [WIDTH-1:0] K [0:N-1][0:N-1],
    input  wire signed [WIDTH-1:0] V [0:N-1][0:N-1],
    output reg  done,
    output reg  signed [OUTW-1:0] out_vec [0:N-1]
);

    reg signed [OUTW-1:0] dot_results [0:N-1];
    reg [15:0] softmax_out [0:N-1];
    reg dot_done, soft_done;

    integer i,j;

    // Dot products (Q × each K row)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            dot_done <= 0;
        end else if (start) begin
            for (i=0; i<N; i=i+1) begin
                dot_results[i] = 0;
                for (j=0; j<N; j=j+1)
                    dot_results[i] = dot_results[i] + Q[j]*K[i][j];
            end
            dot_done <= 1;
        end else dot_done <= 0;
    end

    // Softmax (toy normalize)
    reg [31:0] sum;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            soft_done <= 0;
        end else if (dot_done) begin
            sum = 0;
            for (i=0; i<N; i=i+1) sum = sum + dot_results[i];
            for (i=0; i<N; i=i+1)
                softmax_out[i] <= (dot_results[i] * (1<<8)) / sum;
            soft_done <= 1;
        end else soft_done <= 0;
    end

    // Multiply by V
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            done <= 0;
        end else if (soft_done) begin
            for (j=0; j<N; j=j+1) begin
                out_vec[j] = 0;
                for (i=0; i<N; i=i+1)
                    out_vec[j] = out_vec[j] + softmax_out[i]*V[i][j];
            end
            done <= 1;
        end else done <= 0;
    end
endmodule
