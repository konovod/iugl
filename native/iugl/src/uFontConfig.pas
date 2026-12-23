unit uFontConfig;
{$mode delphi}{$H+}

{ Минимальные C ABI-объявления Fontconfig для подбора шрифтов на Linux. }

interface

type
  PFcPattern = Pointer;

const
  FC_MATCH_PATTERN = 0;
  FC_RESULT_MATCH = 0;
  FC_WEIGHT_REGULAR = 80;
  FC_WEIGHT_BOLD = 200;

function FcPatternCreate: PFcPattern; cdecl; external 'fontconfig';
procedure FcPatternDestroy(p: PFcPattern); cdecl; external 'fontconfig';
function FcPatternAddString(p: PFcPattern; obj: PAnsiChar; s: PAnsiChar): Integer; cdecl; external 'fontconfig';
function FcPatternAddInteger(p: PFcPattern; obj: PAnsiChar; i: Integer): Integer; cdecl; external 'fontconfig';
function FcConfigSubstitute(config: Pointer; p: PFcPattern; kind: Integer): Integer; cdecl; external 'fontconfig';
procedure FcDefaultSubstitute(p: PFcPattern); cdecl; external 'fontconfig';
function FcFontMatch(config: Pointer; p: PFcPattern; result: PInteger): PFcPattern; cdecl; external 'fontconfig';
function FcPatternGetString(p: PFcPattern; obj: PAnsiChar; n: Integer; s: PPAnsiChar): Integer; cdecl; external 'fontconfig';
function FcPatternGetInteger(p: PFcPattern; obj: PAnsiChar; n: Integer; i: PInteger): Integer; cdecl; external 'fontconfig';

implementation

end.
