// Copyright 2026 The Go Authors. All rights reserved.
// Use of this source code is governed by a BSD-style
// license that can be found in the LICENSE file.

//go:build goexperiment.cgobindings && race && !cgo && linux && sparc64

#include "textflag.h"

// These run in a register window of their own: constants and shifts
// use registers that a C caller expects to survive.

// int __popcountdi2(unsigned long x)
TEXT __popcountdi2(SB),NOSPLIT|NOFRAME,$0-0
	SAVE	$-176, RSP, RSP
	MOVD	$0x5555555555555555, L1
	SRLD	$1, I0, L0
	AND	L1, L0, L0
	SUB	L0, I0, I0
	MOVD	$0x3333333333333333, L1
	SRLD	$2, I0, L0
	AND	L1, L0, L0
	AND	L1, I0, I0
	ADD	L0, I0, I0
	SRLD	$4, I0, L0
	ADD	L0, I0, I0
	MOVD	$0x0f0f0f0f0f0f0f0f, L1
	AND	L1, I0, I0
	SRLD	$8, I0, L0
	ADD	L0, I0, I0
	SRLD	$16, I0, L0
	ADD	L0, I0, I0
	SRLD	$32, I0, L0
	ADD	L0, I0, I0
	AND	$0x7f, I0, I0
	RESTORE	ZR, ZR, ZR
	RET

// int __clzdi2(unsigned long x)
TEXT __clzdi2(SB),NOSPLIT|NOFRAME,$0-0
	SAVE	$-176, RSP, RSP
	MOVD	$64, L0
	CMP	ZR, I0
	BED	done
	MOVD	ZR, L0
	SRLD	$32, I0, L1
	CMP	ZR, L1
	BNED	b16
	ADD	$32, L0, L0
	SLLD	$32, I0, I0
b16:
	SRLD	$48, I0, L1
	CMP	ZR, L1
	BNED	b8
	ADD	$16, L0, L0
	SLLD	$16, I0, I0
b8:
	SRLD	$56, I0, L1
	CMP	ZR, L1
	BNED	b4
	ADD	$8, L0, L0
	SLLD	$8, I0, I0
b4:
	SRLD	$60, I0, L1
	CMP	ZR, L1
	BNED	b2
	ADD	$4, L0, L0
	SLLD	$4, I0, I0
b2:
	SRLD	$62, I0, L1
	CMP	ZR, L1
	BNED	b1
	ADD	$2, L0, L0
	SLLD	$2, I0, I0
b1:
	SRLD	$63, I0, L1
	CMP	ZR, L1
	BNED	done
	ADD	$1, L0, L0
done:
	MOVD	L0, I0
	RESTORE	ZR, ZR, ZR
	RET
