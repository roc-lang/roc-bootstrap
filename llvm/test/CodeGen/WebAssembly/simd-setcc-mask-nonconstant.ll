; RUN: llc < %s -mtriple=wasm32-unknown-unknown -mattr=+simd128 -O2 | FileCheck %s

; A bitcast vector mask compared against a non-constant integer is not an
; any_true or all_true reduction. The combine must leave it alone instead of
; reading the non-constant operand as a constant.

target triple = "wasm32-unknown-unknown"

; CHECK-LABEL: mask_ne_nonconstant:
; CHECK: i8x16.bitmask
; CHECK-NOT: v128.any_true
; CHECK-NOT: i8x16.all_true
; CHECK: i32.ne
define i1 @mask_ne_nonconstant(<16 x i8> %v, i1 %invert) {
  %m = icmp eq <16 x i8> %v, splat (i8 32)
  %bits = bitcast <16 x i1> %m to i16
  %y = sext i1 %invert to i16
  %r = icmp ne i16 %bits, %y
  ret i1 %r
}

; CHECK-LABEL: mask_eq_nonconstant:
; CHECK: i8x16.bitmask
; CHECK-NOT: v128.any_true
; CHECK-NOT: i8x16.all_true
; CHECK: i32.eq
define i1 @mask_eq_nonconstant(<16 x i8> %v, i16 %y) {
  %m = icmp eq <16 x i8> %v, splat (i8 32)
  %bits = bitcast <16 x i1> %m to i16
  %r = icmp eq i16 %bits, %y
  ret i1 %r
}
