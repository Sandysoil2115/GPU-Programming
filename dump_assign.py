
import triton
import triton.language as tl
from pathlib import Path

from triton.compiler import ASTSource, compile
from triton.backends.compiler import GPUTarget


@triton.jit
def multiply_kernel(
    A, B, C,
    M: tl.constexpr,
    N: tl.constexpr,
    K: tl.constexpr,
    BLOCK: tl.constexpr,
):
    idx = tl.program_id(0) * BLOCK + tl.arange(0, BLOCK)

    i = idx // N
    j = idx % N
    mask = idx < M * N

    acc = tl.full((BLOCK,), 0, dtype=tl.int32)

    for k in range(K):
        a = tl.load(A + i * K + k, mask=mask, other=0)
        b = tl.load(B + k * N + j, mask=mask, other=0)
        acc += a * b

    tl.store(C + idx, acc, mask=mask)


def main():
    M, K, N = 1023, 1024, 1023
    BLOCK = 128

    # Target: NVIDIA compute capability 8.9.
    # Verify this matches your GPU before compiling.
    target = GPUTarget("cuda", 89, 32)

    signature = {
        "A": "*i32",
        "B": "*i32",
        "C": "*i32",
        "M": "constexpr",
        "N": "constexpr",
        "K": "constexpr",
        "BLOCK": "constexpr",
    }

    constexprs = {
        "M": M,
        "N": N,
        "K": K,
        "BLOCK": BLOCK,
    }

    source = ASTSource(
        fn=multiply_kernel,
        signature=signature,
        constexprs=constexprs,
    )

    backend = triton.compiler.make_backend(target)
    options = backend.parse_options({
        "num_warps": 4,
        "num_stages": 2,
    })

    compiled = compile(
        source,
        target=target,
        options=options.__dict__,
    )

    out = Path("gemm_dumps")
    out.mkdir(exist_ok=True)

    print("Triton version:", triton.__version__)
    print("Target:", target)
    print("Available stages:", list(compiled.asm.keys()))

    files = {
        "ttir": "01_ttir.mlir",
        "ttgir": "02_ttgir.mlir",
        "llir": "03_llvm.ll",
        "ptx": "04_kernel.ptx",
    }

    for stage, filename in files.items():
        if stage in compiled.asm:
            path = out / filename
            path.write_text(compiled.asm[stage])
            print(f"Saved {stage}: {path}")
        else:
            print(f"{stage} was not returned by the compiler.")

    print("Output directory:", out.resolve())


if __name__ == "__main__":
    main()

