; ModuleID = 'LLVMDialectModule'
source_filename = "LLVMDialectModule"
target datalayout = "e-p3:32:32-p4:32:32-p5:32:32-p6:32:32-p7:32:32-i64:64-i128:128-i256:256-v16:16-v32:32-n16:32:64"

; Function Attrs: nounwind
define ptx_kernel void @multiply_kernel(ptr addrspace(1) %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) readnone captures(none) %3, ptr addrspace(1) readnone captures(none) %4) local_unnamed_addr #0 !dbg !4 {
  %6 = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x(), !dbg !11
  %7 = shl i32 %6, 7, !dbg !11
  %8 = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x(), !dbg !12
  %9 = and i32 %8, 127, !dbg !12
  %10 = or disjoint i32 %7, %9, !dbg !11
  %11 = sdiv i32 %10, 1023, !dbg !13
  %12 = mul i32 %11, 1023, !dbg !14
  %.decomposed = sub i32 %10, %12, !dbg !14
  %13 = icmp slt i32 %10, 1046529, !dbg !15
  %14 = shl i32 %11, 10, !dbg !16
  %15 = sext i32 %14 to i64, !dbg !17
  %16 = getelementptr [4 x i8], ptr addrspace(1) %0, i64 %15, !dbg !17
  %17 = sext i32 %.decomposed to i64
  %invariant.gep = getelementptr [4 x i8], ptr addrspace(1) %1, i64 %17, !dbg !18
  br label %18, !dbg !18

18:                                               ; preds = %5, %18
  %indvars.iv = phi i64 [ 0, %5 ], [ %indvars.iv.next, %18 ]
  %19 = phi i32 [ 0, %5 ], [ %24, %18 ]
  %20 = getelementptr [4 x i8], ptr addrspace(1) %16, i64 %indvars.iv, !dbg !17
  %21 = tail call i32 asm sideeffect "mov.u32 $0, 0x0;\0A\09@$2 ld.global.b32 { $0 }, [ $1 + 0 ];", "=r,l,b"(ptr addrspace(1) %20, i1 %13) #2, !dbg !19
  %gep.idx = mul i64 %indvars.iv, 4092, !dbg !20
  %gep = getelementptr i8, ptr addrspace(1) %invariant.gep, i64 %gep.idx, !dbg !20
  %22 = tail call i32 asm sideeffect "mov.u32 $0, 0x0;\0A\09@$2 ld.global.b32 { $0 }, [ $1 + 0 ];", "=r,l,b"(ptr addrspace(1) %gep, i1 %13) #2, !dbg !21
  %23 = mul i32 %22, %21, !dbg !22
  %24 = add i32 %23, %19, !dbg !23
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1, !dbg !18
  %exitcond.not = icmp eq i64 %indvars.iv.next, 1024, !dbg !18
  br i1 %exitcond.not, label %25, label %18, !dbg !18

25:                                               ; preds = %18
  %26 = sext i32 %10 to i64, !dbg !24
  %27 = getelementptr [4 x i8], ptr addrspace(1) %2, i64 %26, !dbg !24
  tail call void asm sideeffect "@$2 st.global.b32 [ $1 + 0 ], { $0 };", "r,l,b"(i32 %24, ptr addrspace(1) %27, i1 %13) #2, !dbg !25
  ret void, !dbg !26
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 2147483647) i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 1024) i32 @llvm.nvvm.read.ptx.sreg.tid.x() #1

attributes #0 = { nounwind "nvvm.reqntid"="128" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3}

!0 = distinct !DICompileUnit(language: DW_LANG_C, file: !1, producer: "triton", isOptimized: true, runtimeVersion: 0, emissionKind: LineTablesOnly)
!1 = !DIFile(filename: "dump_assign.py", directory: "/home/sky/Documents/Sem5/GPU/Tutorial")
!2 = !{i32 2, !"Debug Info Version", i32 3}
!3 = !{i32 4, !"nvvm-reflect-ftz", i32 1}
!4 = distinct !DISubprogram(name: "multiply_kernel", linkageName: "multiply_kernel", scope: !1, file: !1, line: 11, type: !5, scopeLine: 11, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0)
!5 = !DISubroutineType(cc: DW_CC_normal, types: !6)
!6 = !{null, !7, !7, !7, !9, !9}
!7 = !DIDerivedType(tag: DW_TAG_pointer_type, name: "pointer", baseType: !8, size: 64, dwarfAddressSpace: 1)
!8 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!9 = !DIDerivedType(tag: DW_TAG_pointer_type, name: "pointer", baseType: !10, size: 64, dwarfAddressSpace: 1)
!10 = !DIBasicType(name: "unknown_type", encoding: DW_ATE_signed)
!11 = !DILocation(line: 18, column: 11, scope: !4)
!12 = !DILocation(line: 18, column: 38, scope: !4)
!13 = !DILocation(line: 20, column: 9, scope: !4)
!14 = !DILocation(line: 21, column: 9, scope: !4)
!15 = !DILocation(line: 22, column: 12, scope: !4)
!16 = !DILocation(line: 27, column: 25, scope: !4)
!17 = !DILocation(line: 27, column: 21, scope: !4)
!18 = !DILocation(line: 26, column: 5, scope: !4)
!19 = !DILocation(line: 27, column: 13, scope: !4)
!20 = !DILocation(line: 28, column: 21, scope: !4)
!21 = !DILocation(line: 28, column: 13, scope: !4)
!22 = !DILocation(line: 29, column: 16, scope: !4)
!23 = !DILocation(line: 29, column: 9, scope: !4)
!24 = !DILocation(line: 31, column: 14, scope: !4)
!25 = !DILocation(line: 31, column: 5, scope: !4)
!26 = !DILocation(line: 11, column: 1, scope: !4)
