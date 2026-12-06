// Copyright 2026 The Go Authors. All rights reserved.
// Use of this source code is governed by a BSD-style
// license that can be found in the LICENSE file.

//go:build goexperiment.runtimecgopurego && unix && sparc64

#include "go_asm.h"
#include "textflag.h"
#include "funcdata.h"

// The entry points below are called from C. Most of them open a register
// window first, as crosscall2 in gcc_sparc64.S does, so that Go code
// runs in a window of its own and the C caller's locals stay out of
// reach. Go's prologues and epilogues keep RFP and OLR in the window they
// run in and read the caller's anchors from [sp+40] and [sp+136], so
// each entry publishes those before calling Go.

// cgoCallTrampoline is called by runtime.asmcgocall or
// runtime.asmcgocall_no_g in the C window they open, with %o0 pointing
// to a cgoCallFrame. It is an ordinary framed function: the C function
// it calls opens its own window, so this one survives the call.
TEXT ·cgoCallTrampoline(SB),NOSPLIT,$16-0
	NO_LOCAL_POINTERS
	MOVD	R8, (176+0)(BSP)
	MOVD	cgoCallFrame_fn(R8), R1
	MOVD	cgoCallFrame_a1(R8), R9
	MOVD	cgoCallFrame_a2(R8), R10
	MOVD	cgoCallFrame_a3(R8), R11
	MOVD	cgoCallFrame_a4(R8), R12
	MOVD	cgoCallFrame_a5(R8), R13
	MOVD	cgoCallFrame_a0(R8), R8
	CALL	(R1)
	MOVD	(176+0)(BSP), R9
	MOVD	R8, cgoCallFrame_r1(R9)
	MOVD	ZR, R8
	RET

// Publish the anchors of a window just opened with SAVE.
#define CGO_ANCHORS \
	MOVD	R30, RFP; \
	MOVD	R30, (40)(BSP); \
	MOVD	OLR, (120)(BSP); \
	MOVD	OLR, (136)(BSP); \
	MOVD	ZR, g

// CALL_GO calls a Go function indirectly so that the linker's nosplit
// check does not count the Go function's stack usage: these entry points
// are only called from C, on a C stack.
#define CALL_GO(fn) \
	MOVD	$fn(SB), L0; \
	CALL	(L0)

// crosscall2 is gcc_sparc64.S's crosscall2, for when there is no C half.
//
// func crosscall2(fn, a unsafe.Pointer, n int32, ctxt uintptr)
TEXT crosscall2(SB),NOSPLIT|NOFRAME,$0
	SAVE	$-(176+16), RSP, RSP
	FLUSHW
	MOVD	R30, (40)(BSP)
	MOVD	OLR, (120)(BSP)
	MOVD	OLR, (136)(BSP)
	MOVD	R30, RFP
	MOVD	R30, (176+0)(BSP)
	MOVD	OLR, (176+8)(BSP)
	MOVD	I0, O0
	MOVD	I1, O1
	MOVD	I2, O2
	MOVD	I3, O3
	CALL	crosscall2_flat(SB)
	RNOP
	// See crosscall2 in gcc_sparc64.S: a recovered panic can come back
	// here in a nested crosscall2's window.
	MOVD	(176+0)(BSP), R30
	MOVD	(176+8)(BSP), OLR
	RESTORE	ZR, ZR, ZR
	RET

TEXT _cgo_wait_runtime_init_done(SB),NOSPLIT|NOFRAME,$0-0
	SAVE	$-(176+16), RSP, RSP
	MOVUW	·runtime_init_done(SB), L0
	MOVD	$2, L1
	CMP	L1, L0
	BNED	slow
	MOVD	·cgo_context_function(SB), L0
	CMP	ZR, L0
	BNED	slow
	MOVD	ZR, I0
	RESTORE	ZR, ZR, ZR
	RET
slow:
	FLUSHW
	CGO_ANCHORS
	CALL_GO(·cgoWaitRuntimeInitDone)
	MOVD	(176+0)(BSP), I0
	RESTORE	ZR, ZR, ZR
	RET

TEXT _cgo_release_context(SB),NOSPLIT|NOFRAME,$0-0
	CMP	ZR, R8
	BED	done
	SAVE	$-(176+16), RSP, RSP
	FLUSHW
	CGO_ANCHORS
	MOVD	I0, (176+0)(BSP)
	CALL_GO(·cgoReleaseContext)
	RNOP
	RESTORE	ZR, ZR, ZR
done:
	RET

TEXT ·pthreadKeyDestructor(SB),NOSPLIT|NOFRAME,$0-0
	SAVE	$-176, RSP, RSP
	MOVD	ZR, O0
	MOVD	I0, O1
	MOVD	ZR, O2
	MOVD	ZR, O3
	CALL	crosscall2(SB)
	RNOP
	RESTORE	ZR, ZR, ZR
	RET

// x_cgo_threadentry is crosscall1 in gcc_sparc64.S: flat, with every
// register C expects to survive saved by hand. See there for why.
#define TE_SAVED 192
#define TE_SCRATCH (TE_SAVED + 17*8 + 8)
#define TE_FRAME (TE_SCRATCH + 192)

TEXT ·x_cgo_threadentry(SB),NOSPLIT|NOFRAME,$0-0
	ADD	$-TE_FRAME, RSP
	FLUSHW
	MOVD	R16, (TE_SAVED+0)(BSP)
	MOVD	R17, (TE_SAVED+8)(BSP)
	MOVD	R18, (TE_SAVED+16)(BSP)
	MOVD	R19, (TE_SAVED+24)(BSP)
	MOVD	R20, (TE_SAVED+32)(BSP)
	MOVD	R21, (TE_SAVED+40)(BSP)
	MOVD	g, (TE_SAVED+48)(BSP)
	MOVD	R23, (TE_SAVED+56)(BSP)
	MOVD	R24, (TE_SAVED+64)(BSP)
	MOVD	R25, (TE_SAVED+72)(BSP)
	MOVD	R26, (TE_SAVED+80)(BSP)
	MOVD	R27, (TE_SAVED+88)(BSP)
	MOVD	R28, (TE_SAVED+96)(BSP)
	MOVD	R29, (TE_SAVED+104)(BSP)
	MOVD	R30, (TE_SAVED+112)(BSP)
	MOVD	R31, (TE_SAVED+120)(BSP)
	MOVD	LR, (TE_SAVED+128)(BSP)

	MOVD	R30, (40)(BSP)
	MOVD	R31, (136)(BSP)
	MOVD	R30, RFP
	MOVD	R8, (176+0)(BSP)
	MOVD	ZR, g

	// Park %i6 on the scratch region at the top of this frame, with its
	// own %i6 image pointing back at itself.
	ADD	$TE_SCRATCH, RSP, R30
	MOVD	R30, (2047+112)(R30)

	MOVD	$·threadentry(SB), R1
	CALL	(R1)

	MOVD	(TE_SAVED+0)(BSP), R16
	MOVD	(TE_SAVED+8)(BSP), R17
	MOVD	(TE_SAVED+16)(BSP), R18
	MOVD	(TE_SAVED+24)(BSP), R19
	MOVD	(TE_SAVED+32)(BSP), R20
	MOVD	(TE_SAVED+40)(BSP), R21
	MOVD	(TE_SAVED+48)(BSP), g
	MOVD	(TE_SAVED+56)(BSP), R23
	MOVD	(TE_SAVED+64)(BSP), R24
	MOVD	(TE_SAVED+72)(BSP), R25
	MOVD	(TE_SAVED+80)(BSP), R26
	MOVD	(TE_SAVED+88)(BSP), R27
	MOVD	(TE_SAVED+96)(BSP), R28
	MOVD	(TE_SAVED+104)(BSP), R29
	MOVD	(TE_SAVED+112)(BSP), R30
	MOVD	(TE_SAVED+120)(BSP), R31
	MOVD	(TE_SAVED+128)(BSP), LR
	ADD	$TE_FRAME, RSP
	MOVD	ZR, R8
	RET

// x_cgo_init is called by runtime.rt0_go with g, setg_gcc, &tls_g and
// the TLS base in %o0-%o3.
TEXT x_cgo_init<>(SB),NOSPLIT|NOFRAME,$0-0
	SAVE	$-(176+32), RSP, RSP
	FLUSHW
	CGO_ANCHORS
	MOVD	I0, (176+0)(BSP)
	MOVD	I1, (176+8)(BSP)
	MOVD	I2, (176+16)(BSP)
	MOVD	I3, (176+24)(BSP)
	CALL_GO(·cgoInit)
	RNOP
	RESTORE	ZR, ZR, ZR
	RET
GLOBL _cgo_init(SB), NOPTR, $8
DATA _cgo_init+0(SB)/8, $x_cgo_init<>(SB)
