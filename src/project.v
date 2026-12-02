`default_nettype none

module tt_um_alphanum_decoder (
    input  wire [7:0] ui_in,    // [6:0] Código ASCII, [7] Polaridad (0=Cátodo común, 1=Ánodo común)
    output wire [7:0] uo_out,   // Segmentos exteriores: {G2, G1, F, E, D, C, B, A}
    input  wire [7:0] uio_in,   // No usado
    output wire [7:0] uio_out,  // Segmentos interiores: {2'b00, N, M, L, K, J, H}
    output wire [7:0] uio_oe,   // 1 = salida
    input  wire       ena,      // Siempre 1 cuando el diseño está activo
    input  wire       clk,      // Reloj (no usado en lógica combinacional)
    input  wire       rst_n     // Reset activo en bajo (no usado)
);

    // Configurar todos los pines bidireccionales como salidas
    assign uio_oe = 8'hFF;

    wire [6:0] ascii_in = ui_in[6:0];
    wire       inv_pol  = ui_in[7];

    // Normalizar minúsculas ('a'-'z' -> 'A'-'Z')
    wire [6:0] char_norm = (ascii_in >= 7'h61 && ascii_in <= 7'h7A)
                           ? (ascii_in - 7'h20)
                           : ascii_in;

    // Orden de bits: {N, M, L, K, J, H, G2, G1, F, E, D, C, B, A}
    reg [13:0] segs;

    always @(*) begin
        case (char_norm)
            // --- Números (0-9) ---
            "0": segs = 14'b100100_00_111111;
            "1": segs = 14'b000000_00_000110;
            "2": segs = 14'b000000_11_011011;
            "3": segs = 14'b000000_11_001111;
            "4": segs = 14'b000000_11_100110;
            "5": segs = 14'b000000_11_101101;
            "6": segs = 14'b000000_11_111101;
            "7": segs = 14'b000000_00_000111;
            "8": segs = 14'b000000_11_111111;
            "9": segs = 14'b000000_11_101111;

            // --- Letras (A-Z) ---
            "A": segs = 14'b000000_11_110111;
            "B": segs = 14'b010010_10_001111;
            "C": segs = 14'b000000_00_111001;
            "D": segs = 14'b010010_00_001111;
            "E": segs = 14'b000000_11_111001;
            "F": segs = 14'b000000_11_110001;
            "G": segs = 14'b000000_10_111101;
            "H": segs = 14'b000000_11_110110;
            "I": segs = 14'b010010_00_001001;
            "J": segs = 14'b000000_00_011110;
            "K": segs = 14'b001100_01_110000;
            "L": segs = 14'b000000_00_111000;
            "M": segs = 14'b000101_00_110110;
            "N": segs = 14'b001001_00_110110;
            "O": segs = 14'b000000_00_111111;
            "P": segs = 14'b000000_11_110011;
            "Q": segs = 14'b001000_00_111111;
            "R": segs = 14'b001000_11_110011;
            "S": segs = 14'b000000_11_101101;
            "T": segs = 14'b010010_00_000001;
            "U": segs = 14'b000000_00_111110;
            "V": segs = 14'b100100_00_110000;
            "W": segs = 14'b101000_00_110110;
            "X": segs = 14'b101101_00_000000;
            "Y": segs = 14'b010101_00_000000;
            "Z": segs = 14'b100100_00_001001;

            // --- Símbolos básicos ---
            " ": segs = 14'b000000_00_000000;
            "-": segs = 14'b000000_11_000000;
            "_": segs = 14'b000000_00_001000;
            "=": segs = 14'b000000_11_001000;
            "+": segs = 14'b010010_11_000000;
            "/": segs = 14'b100100_00_000000;
            "*": segs = 14'b111111_11_000000;
            "?": segs = 14'b010000_10_000011;

            default: segs = 14'b000000_00_000000;
        endcase
    end

    // Invertir salidas si se selecciona ánodo común (ui_in[7] == 1)
    wire [13:0] segs_out = inv_pol ? ~segs : segs;

    assign uo_out  = segs_out[7:0];
    assign uio_out = {2'b00, segs_out[13:8]};

    // Consumir señales no usadas para evitar warnings en Yosys/Verilator
    wire _unused = &{ena, clk, rst_n, uio_in, 1'b0};

endmodule
