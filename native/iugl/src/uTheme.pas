unit uTheme;
{$mode delphi}{$H+}

{ Палитра, геометрия и вспомогательные типы. Значения перенесены из
  html-static/css/app.css и js/dom.js (они, в свою очередь, из Delphi FMX). }

interface

uses
  SysUtils;

type
  TColor32 = LongWord;

  TRectI = record
    L, T, R, B: Integer;
  end;

function C(R, G, B: Byte; A: Byte): TColor32; overload;
function C(R, G, B: Byte): TColor32; overload;
function WithAlpha(Color: TColor32; A: Byte): TColor32;
function MixColor(A, B: TColor32; T: Single): TColor32;
function PtInRect(const R: TRectI; X, Y: Integer): Boolean;
function RectMake(L, T, R, B: Integer): TRectI;

const
  SCREEN_W       = 1920;
  SCREEN_H       = 1080;
  TOPBAR_H       = 60;
  CONTENT_H      = 960;
  BOTTOM_H       = 60;
  CONTENT_Y      = 60;
  BOTTOM_Y       = 1020;

  SCROLL_X       = 1864;
  SCROLL_W       = 56;

  PLAY_COUNT     = 500;
  MOTOR_COUNT    = 200;
  SCENE_COUNT    = 10;

  PLAY_TOP       = 20;
  PLAY_PITCH     = 86;

  MOTOR_COLS     = 10;
  MOTOR_ROWS     = 20;
  MOTOR_TILE     = 150;
  MOTOR_GAP      = 24;
  MOTOR_PITCH    = 174;
  MOTOR_GRID_TOP = 16;
  MOTOR_GRID_LEFT = 74;

  SCENE_LEFT     = 160;
  SCENE_PITCH    = 240;

  TAB_PLAYS_X    = 794;
  TAB_MOTORS_X   = 905;
  TAB_SCENES_X   = 1016;
  TAB_W          = 111;

  { Палитра SPEC §11 }
  clBg           = $FF2F332C;
  clPanel        = $FF293028;
  clStrip        = $FF2A3028;
  clText         = $FFCCCCCC;
  clTextPlay     = $FFA9A9A9;
  clTextDim      = $FF7E807B;
  clTextOff      = $FF666666;
  clRowLight     = $FF3A4037;
  clBorder       = $FFE6E6E6;
  clBorderGroup  = $FF747474;
  clGreen        = $FF6DBE0A;
  clSelect       = $FFFFEF00;
  clSelectFill   = $FFF8F1A0;
  clMarkYellow   = $FFFFFF00;
  clMarkGreen    = $FF00FF00;
  clRed          = $FFFF0000;
  clBusy         = $FF00C2E6;
  clPurple       = $FFB36BFF;
  clOffGray      = $FF70776A;
  clTrack        = $FF1A1A1A;
  clScroll       = $FF808080;
  clInner        = $FF272B24;
  clDialogLine   = $FF7F817C;
  clOrange       = $FFB07A2A;
  clGrayBtn      = $FF585A55;
  clOkOffBg      = $FF3A4A1A;
  clOkOffText    = $FF9AA57E;
  clWhite        = $FFFFFFFF;
  clBlack        = $FF000000;
  clBracketGray  = $FF818181;
  clLoadYellow   = $FFF0E68C;
  clLoadRed      = $FFF08080;
  clGroupText    = $FFBAB9B7;
  clWeight       = $FFE0FFFF;
  clBarLimit     = $FF800000;
  clSpeedBase    = $FF5A5A5A;
  clCaret        = $FFFFFFFF;

  { Сцены }
  BAR_W          = 75.0;
  BAR_H          = 450.0;
  BAR_SCALE      = 405.0;   { 0.9 * 450, как в Delphi DrawSceneBars }

implementation

function C(R, G, B: Byte; A: Byte): TColor32;
begin
  Result := (LongWord(A) shl 24) or (LongWord(R) shl 16) or
            (LongWord(G) shl 8) or LongWord(B);
end;

function C(R, G, B: Byte): TColor32;
begin
  Result := C(R, G, B, 255);
end;

function WithAlpha(Color: TColor32; A: Byte): TColor32;
begin
  Result := (Color and $00FFFFFF) or (LongWord(A) shl 24);
end;

function MixColor(A, B: TColor32; T: Single): TColor32;
var
  ar, ag, ab, aa, br, bg, bb, ba: Integer;
begin
  if T < 0 then T := 0;
  if T > 1 then T := 1;
  ar := (A shr 16) and $FF; ag := (A shr 8) and $FF; ab := A and $FF;
  aa := (A shr 24) and $FF;
  br := (B shr 16) and $FF; bg := (B shr 8) and $FF; bb := B and $FF;
  ba := (B shr 24) and $FF;
  Result := C(Byte(Round(ar + (br - ar) * T)),
              Byte(Round(ag + (bg - ag) * T)),
              Byte(Round(ab + (bb - ab) * T)),
              Byte(Round(aa + (ba - aa) * T)));
end;

function RectMake(L, T, R, B: Integer): TRectI;
begin
  Result.L := L; Result.T := T; Result.R := R; Result.B := B;
end;

function PtInRect(const R: TRectI; X, Y: Integer): Boolean;
begin
  Result := (X >= R.L) and (X < R.R) and (Y >= R.T) and (Y < R.B);
end;

end.
