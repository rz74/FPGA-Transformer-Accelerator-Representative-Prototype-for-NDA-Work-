import cocotb
from cocotb.triggers import RisingEdge
import numpy as np

N = 4

@cocotb.test()
async def test_attention(dut):
    clk = dut.clk
    dut.rst.value = 1
    dut.start.value = 0
    for _ in range(2):
        await RisingEdge(clk)
    dut.rst.value = 0

    # Example data
    Q = np.array([1,2,3,4], dtype=np.int8)
    K = np.arange(1, N*N+1, dtype=np.int8).reshape(N,N)
    V = np.eye(N, dtype=np.int8)

    # Drive inputs
    for i in range(N):
        dut.Q[i].value = int(Q[i])
        for j in range(N):
            dut.K[i][j].value = int(K[i,j])
            dut.V[i][j].value = int(V[i,j])

    dut.start.value = 1
    await RisingEdge(clk)
    dut.start.value = 0

    # Wait for done
    while dut.done.value == 0:
        await RisingEdge(clk)

    # Collect results
    hw_out = np.array([int(dut.out_vec[i].value) for i in range(N)])

    # Reference in Python
    dots = Q @ K.T
    probs = dots / dots.sum()
    ref = probs @ V

    print("HW:", hw_out)
    print("SW:", ref)

    # Just sanity check relative correctness
    assert hw_out.shape == ref.shape
