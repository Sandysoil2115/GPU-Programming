
import torch
import triton
import triton.language as tl


@triton.jit
def init_kernel(A, B, C,
                M: tl.constexpr,
                N: tl.constexpr,
                K: tl.constexpr,
                BLOCK: tl.constexpr):

    idx = tl.program_id(0) * BLOCK + tl.arange(0, BLOCK)
    mask_a = idx < M * K
    mask_b = idx < K * N
    mask_c = idx < M * N

    # Initialize A (M x K)
    row_a = idx // K
    col_a = idx % K
    tl.store(A + idx, col_a, mask=mask_a)

    # Initialize B (K x N)
    row_b = idx // N
    col_b = idx % N
    tl.store(B + idx, col_b, mask=mask_b)

    # Initialize C (M x N)
    tl.store(C + idx, 0, mask=mask_c)


@triton.jit
def multiply_kernel(A, B, C,
                    M: tl.constexpr,
                    N: tl.constexpr,
                    K: tl.constexpr,
                    BLOCK: tl.constexpr):

    idx = tl.program_id(0) * BLOCK + tl.arange(0, BLOCK)

    # One lane per output element C[i, j]
    i = idx // N
    j = idx % N
    mask = idx < M * N

    acc = tl.full((BLOCK,), 0, dtype=tl.int32)

    # Sequential reduction over K
    for k in range(K):
        a = tl.load(A + i * K + k, mask=mask, other=0)
        b = tl.load(B + k * N + j, mask=mask, other=0)
        acc += a * b

    tl.store(C + idx, acc, mask=mask)


def main():
    M, K, N = 1023, 1024, 1023
    BLOCK = 128

    A = torch.empty((M, K), device="cuda", dtype=torch.int32)
    B = torch.empty((K, N), device="cuda", dtype=torch.int32)
    C = torch.empty((M, N), device="cuda", dtype=torch.int32)

    grid_a = (triton.cdiv(M * K, BLOCK),)
    grid_b = (triton.cdiv(K * N, BLOCK),)
    grid_c = (triton.cdiv(M * N, BLOCK),)

    init_kernel[grid_a](A, B, C, M, N, K, BLOCK)
    multiply_kernel[grid_c](A, B, C, M, N, K, BLOCK)

    torch.cuda.synchronize()

    reference = A @ B
    print("Correct:", torch.equal(C, reference))
    print("A shape:", A.shape)
    print("B shape:", B.shape)
    print("C shape:", C.shape)


if __name__ == "__main__":
    main()

