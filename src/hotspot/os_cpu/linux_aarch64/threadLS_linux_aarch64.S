// Copyright (c) 2015, 2022, Red Hat Inc. All rights reserved.
// Copyright (c) 2024, Oracle and/or its affiliates. All rights reserved.
// DO NOT ALTER OR REMOVE COPYRIGHT NOTICES OR THIS FILE HEADER.
//
// This code is free software; you can redistribute it and/or modify it
// under the terms of the GNU General Public License version 2 only, as
// published by the Free Software Foundation.
//
// This code is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
// FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
// version 2 for more details (a copy is included in the LICENSE file that
// accompanied this code).
//
// You should have received a copy of the GNU General Public License version
// 2 along with this work; if not, write to the Free Software Foundation,
// Inc., 51 Franklin St, Fifth Floor, Boston, MA 02110-1301 USA.
//
// Please contact Oracle, 500 Oracle Parkway, Redwood Shores, CA 94065 USA
// or visit www.oracle.com if you need additional information or have any
// questions.

#include "defs.S.inc"

        // JavaThread::aarch64_get_thread_helper()
        //
        // Return the current thread pointer in x0.
        // Clobber x1, flags.
        // All other registers are preserved,

DECLARE_FUNC(_ZN10JavaThread25aarch64_get_thread_helperEv):
        hint #0x19      // paciasp
        stp x29, x30, [sp, -16]!
#ifdef __ANDROID__
        // Android has thread local variables only since version 10. Before that, the
        // compiler emulates them with a function, which may clobber more registers.
        sub sp, sp, #512
        stp x2, x3, [sp, #0]
        stp x4, x5, [sp, #16]
        stp x6, x7, [sp, #32]
        stp x8, x9, [sp, #48]
        stp x10, x11, [sp, #64]
        stp x12, x13, [sp, #80]
        stp x14, x15, [sp, #96]
        stp x16, x17, [sp, #112]
        stp q0, q1, [sp, #128]
        stp q2, q3, [sp, #160]
        stp q4, q5, [sp, #192]
        stp q6, q7, [sp, #224]
        stp q16, q17, [sp, #256]
        stp q18, q19, [sp, #288]
        stp q20, q21, [sp, #320]
        stp q22, q23, [sp, #352]
        stp q24, q25, [sp, #384]
        stp q26, q27, [sp, #416]
        stp q28, q29, [sp, #448]
        stp q30, q31, [sp, #480]
        adrp x0, :got:__emutls_v._ZN6Thread12_thr_currentE
        ldr x0, [x0, :got_lo12:__emutls_v._ZN6Thread12_thr_currentE]
        bl __emutls_get_address
        ldp x2, x3, [sp, #0]
        ldp x4, x5, [sp, #16]
        ldp x6, x7, [sp, #32]
        ldp x8, x9, [sp, #48]
        ldp x10, x11, [sp, #64]
        ldp x12, x13, [sp, #80]
        ldp x14, x15, [sp, #96]
        ldp x16, x17, [sp, #112]
        ldp q0, q1, [sp, #128]
        ldp q2, q3, [sp, #160]
        ldp q4, q5, [sp, #192]
        ldp q6, q7, [sp, #224]
        ldp q16, q17, [sp, #256]
        ldp q18, q19, [sp, #288]
        ldp q20, q21, [sp, #320]
        ldp q22, q23, [sp, #352]
        ldp q24, q25, [sp, #384]
        ldp q26, q27, [sp, #416]
        ldp q28, q29, [sp, #448]
        ldp q30, q31, [sp, #480]
        add sp, sp, #512
#else
        adrp x0, :tlsdesc:_ZN6Thread12_thr_currentE
        ldr x1, [x0, #:tlsdesc_lo12:_ZN6Thread12_thr_currentE]
        add x0, x0, :tlsdesc_lo12:_ZN6Thread12_thr_currentE
        .tlsdesccall _ZN6Thread12_thr_currentE
        blr x1
        mrs x1, tpidr_el0
        add x0, x1, x0
#endif
        ldr x0, [x0]
        ldp x29, x30, [sp], 16
        hint #0x1d      // autiasp
        ret

        .size _ZN10JavaThread25aarch64_get_thread_helperEv, .-_ZN10JavaThread25aarch64_get_thread_helperEv

/* Emit .note.gnu.property section in case of PAC or BTI being enabled.
 * For more details see "ELF for the Arm(R) 64-bit Architecture (AArch64)".
 * https://github.com/ARM-software/abi-aa/blob/main/aaelf64/aaelf64.rst
 */
#ifdef __ARM_FEATURE_BTI_DEFAULT
    #ifdef __ARM_FEATURE_PAC_DEFAULT
        #define GNU_PROPERTY_AARCH64_FEATURE 3
    #else
        #define GNU_PROPERTY_AARCH64_FEATURE 1
    #endif
#else
    #ifdef __ARM_FEATURE_PAC_DEFAULT
        #define GNU_PROPERTY_AARCH64_FEATURE 2
    #else
        #define GNU_PROPERTY_AARCH64_FEATURE 0
    #endif
#endif

#if (GNU_PROPERTY_AARCH64_FEATURE != 0)
        .pushsection .note.gnu.property, "a"
        .align  3
        .long   4          /* name length */
        .long   0x10       /* data length */
        .long   5          /* note type: NT_GNU_PROPERTY_TYPE_0 */
        .string "GNU"      /* vendor name */
        .long   0xc0000000 /* GNU_PROPERTY_AARCH64_FEATURE_1_AND */
        .long   4          /* pr_datasze */
        .long   GNU_PROPERTY_AARCH64_FEATURE
        .long   0
        .popsection
#endif
