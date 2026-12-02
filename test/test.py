import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_project(dut):
    dut._log.info("Iniciando pruebas del decodificador alfanumerico de 14 segmentos")

    # Configurar reloj de referencia (100 kHz)
    clock = Clock(dut.clk, 10, units="us")
    cocotb.start_soon(clock.start())

    # Inicializar señales
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)

    # Verificar que todos los pines uio esten configurados como salidas
    assert int(dut.uio_oe.value) == 0xFF, f"uio_oe esperado 0xFF, obtenido {hex(int(dut.uio_oe.value))}"

    # Casos de prueba: (caracter_ascii, polaridad, uo_out_esperado, uio_out_esperado)
    test_vectors = [
        (ord("0"), 0, 0x3F, 0x24),  # '0' catodo comun
        (ord("1"), 0, 0x06, 0x00),  # '1' catodo comun
        (ord("A"), 0, 0xF7, 0x00),  # 'A' catodo comun
        (ord("a"), 0, 0xF7, 0x00),  # 'a' minuscula normalizada a 'A'
        (ord("H"), 0, 0xF6, 0x00),  # 'H' catodo comun
        (ord("X"), 0, 0x00, 0x2D),  # 'X' diagonales internas
        (ord("A"), 1, 0x08, 0x3F),  # 'A' anodo comun (invertido)
        (ord("~"), 0, 0x00, 0x00),  # Caracter no soportado -> apagado
    ]

    for char_code, pol, exp_uo, exp_uio in test_vectors:
        dut.ui_in.value = (pol << 7) | (char_code & 0x7F)
        await ClockCycles(dut.clk, 2)

        got_uo = int(dut.uo_out.value)
        got_uio = int(dut.uio_out.value)

        assert got_uo == exp_uo, (
            f"Char '{chr(char_code)}' (pol={pol}): uo_out esperado {hex(exp_uo)}, obtenido {hex(got_uo)}"
        )
        assert got_uio == exp_uio, (
            f"Char '{chr(char_code)}' (pol={pol}): uio_out esperado {hex(exp_uio)}, obtenido {hex(got_uio)}"
        )

    dut._log.info("Todas las pruebas pasaron correctamente")
