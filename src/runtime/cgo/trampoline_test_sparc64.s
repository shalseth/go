// Copyright 2026 The Go Authors. All rights reserved.
// Use of this source code is governed by a BSD-style
// license that can be found in the LICENSE file.

//go:build goexperiment.runtimecgopurego && unix

#include "textflag.h"
#include "funcdata.h"

// Called on g0 by cgoCallTrampoline with a PC buffer in %o0, its size
// in %o1, and runtime.Callers in %o2. Pass Callers(0, buf) its arguments
// on the stack and preserve the registers C expects to survive.
#define SAVED (176+40)

TEXT ·trampolineCallers(SB),NOSPLIT,$160-0
	NO_LOCAL_POINTERS
	MOVD	R16, (SAVED+0)(BSP)
	MOVD	R17, (SAVED+8)(BSP)
	MOVD	R18, (SAVED+16)(BSP)
	MOVD	R19, (SAVED+24)(BSP)
	MOVD	R20, (SAVED+32)(BSP)
	MOVD	g, (SAVED+40)(BSP)
	MOVD	R23, (SAVED+48)(BSP)
	MOVD	R24, (SAVED+56)(BSP)
	MOVD	R25, (SAVED+64)(BSP)
	MOVD	R26, (SAVED+72)(BSP)
	MOVD	R27, (SAVED+80)(BSP)
	MOVD	R28, (SAVED+88)(BSP)
	MOVD	R29, (SAVED+96)(BSP)
	MOVD	ZR, (176+0)(BSP)
	MOVD	R8, (176+8)(BSP)
	MOVD	R9, (176+16)(BSP)
	MOVD	R9, (176+24)(BSP)
	CALL	(R10)
	MOVD	(176+32)(BSP), R8
	MOVD	(SAVED+0)(BSP), R16
	MOVD	(SAVED+8)(BSP), R17
	MOVD	(SAVED+16)(BSP), R18
	MOVD	(SAVED+24)(BSP), R19
	MOVD	(SAVED+32)(BSP), R20
	MOVD	(SAVED+40)(BSP), g
	MOVD	(SAVED+48)(BSP), R23
	MOVD	(SAVED+56)(BSP), R24
	MOVD	(SAVED+64)(BSP), R25
	MOVD	(SAVED+72)(BSP), R26
	MOVD	(SAVED+80)(BSP), R27
	MOVD	(SAVED+88)(BSP), R28
	MOVD	(SAVED+96)(BSP), R29
	RET
