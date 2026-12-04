; RUN: llvm-spirv %s -o %t.spv
; RUN: llvm-spirv --to-text %t.spv -o - | FileCheck %s --check-prefix=CHECK-SPIRV
; RUN: spirv-val %t.spv
; RUN: llvm-spirv -r %t.spv -o %t.rev.bc
; RUN: llvm-dis < %t.rev.bc | FileCheck %s --check-prefix=CHECK-LLVM
; RUN: llvm-spirv -r %t.spv --spirv-target-triple=amdgcn-amd-amdhsa -o - | llvm-dis | FileCheck %s --check-prefix=CHECK-AMDGCN

target triple = "spir64-unknown-unknown"

; CHECK-SPIRV-DAG: Decorate [[#WRAPPER:]] LinkageAttributes "spirv.llvm_memset_inline_p0_i64" Export
; CHECK-SPIRV-DAG: TypeInt [[#I8:]] 8 0
; CHECK-SPIRV-DAG: Constant [[#I8]] [[#C21:]] 21
; CHECK-SPIRV-DAG: ConstantComposite [[#]] [[#INIT:]] [[#C21]] [[#C21]] [[#C21]] [[#C21]]

; CHECK-SPIRV: Variable [[#]] [[#A:]] 7
; CHECK-SPIRV: Store [[#]] [[#INIT]] 2 4
; CHECK-SPIRV: FunctionCall [[#]] [[#]] [[#WRAPPER]] [[#A]]

; CHECK-LLVM: store [4 x i8] c"\15\15\15\15", ptr %{{.*}}, align 4
; CHECK-LLVM: call void @llvm.memset.p0.i64(ptr %a, i8 %v, i64 4, i1 false)

; CHECK-AMDGCN: call void @llvm.memset.p5.i64(ptr addrspace(5) %a, i8 %v, i64 4, i1 false)

define spir_kernel void @set(i8 %v) {
entry:
  %a = alloca [4 x i8], align 4
  call void @llvm.memset.inline.p0.i64(ptr align 4 %a, i8 21, i64 4, i1 false)
  call void @llvm.memset.inline.p0.i64(ptr align 4 %a, i8 %v, i64 4, i1 false)
  ret void
}
