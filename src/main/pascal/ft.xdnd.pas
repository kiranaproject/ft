// ft.xdnd.pas — XDND helper utilities, URI-list encoding/decoding, and drop action negotiation
// Copyright (c) 2026 Dio Affriza — SPDX-License-Identifier: MPL-2.0

unit Ft.Xdnd;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Classes, Ft.Widget;

const
  FT_DROP_ACTION_NONE    = 0;
  FT_DROP_ACTION_COPY    = 1;
  FT_DROP_ACTION_MOVE    = 2;
  FT_DROP_ACTION_LINK    = 3;
  FT_DROP_ACTION_ASK     = 4;
  FT_DROP_ACTION_PRIVATE = 5;

  FT_DND_ALLOW_COPY = 1;
  FT_DND_ALLOW_MOVE = 2;
  FT_DND_ALLOW_LINK = 4;

type
  TXdndStringArray = array of string;

function FtXdndPercentDecode(const S: string): string;
function FtXdndPercentEncodePath(const APath: string): string;
function FtXdndUriToLocalPath(const AUri: string): string;
function FtXdndLocalPathToUri(const APath: string): string;
function FtXdndParseUriList(const AData: string): TXdndStringArray;
function FtXdndBuildUriList(const APaths: array of string): string;
function FtXdndHasUriMime(const AMimeList: string): Boolean;
function FtXdndHasTextMime(const AMimeList: string): Boolean;
function FtXdndResolveActionFromModifiers(AState: Cardinal; APreferredAction: Integer;
                                          AAllowedActions: Integer = $07): Integer;

implementation

function HexVal(Ch: Char): Integer;
begin
  if (Ch >= '0') and (Ch <= '9') then
    Result := Ord(Ch) - Ord('0')
  else if (Ch >= 'A') and (Ch <= 'F') then
    Result := 10 + Ord(Ch) - Ord('A')
  else if (Ch >= 'a') and (Ch <= 'f') then
    Result := 10 + Ord(Ch) - Ord('a')
  else
    Result := -1;
end;

function FtXdndPercentDecode(const S: string): string;
var
  i, hi, lo: Integer;
begin
  Result := '';
  i := 1;
  while i <= Length(S) do
  begin
    if (S[i] = '%') and (i + 2 <= Length(S)) then
    begin
      hi := HexVal(S[i + 1]);
      lo := HexVal(S[i + 2]);
      if (hi >= 0) and (lo >= 0) then
      begin
        Result := Result + Chr((hi shl 4) or lo);
        Inc(i, 3);
        Continue;
      end;
    end;
    Result := Result + S[i];
    Inc(i);
  end;
end;

function FtXdndPercentEncodePath(const APath: string): string;
const
  HEX_CHARS: array[0..15] of Char = '0123456789ABCDEF';
var
  i: Integer;
  b: Byte;
begin
  Result := '';
  for i := 1 to Length(APath) do
  begin
    b := Ord(APath[i]);
    if (b >= Ord('A')) and (b <= Ord('Z')) or
       (b >= Ord('a')) and (b <= Ord('z')) or
       (b >= Ord('0')) and (b <= Ord('9')) or
       (b in [Ord('/'), Ord('-'), Ord('_'), Ord('.'), Ord('~')]) then
      Result := Result + Char(b)
    else
      Result := Result + '%' + HEX_CHARS[(b shr 4) and $0F] + HEX_CHARS[b and $0F];
  end;
end;

function FtXdndUriToLocalPath(const AUri: string): string;
var
  s, rest: string;
  slashPos: Integer;
begin
  Result := '';
  s := Trim(AUri);
  if s = '' then Exit;

  if Copy(LowerCase(s), 1, 7) = 'file://' then
  begin
    rest := Copy(s, 8, Length(s) - 7);
    // Support file:///abs/path and file://localhost/abs/path
    if Copy(rest, 1, 1) = '/' then
      Result := FtXdndPercentDecode(rest)
    else
    begin
      slashPos := Pos('/', rest);
      if slashPos > 0 then
      begin
        if LowerCase(Copy(rest, 1, slashPos - 1)) = 'localhost' then
          Result := FtXdndPercentDecode(Copy(rest, slashPos, Length(rest) - slashPos + 1))
        else if LowerCase(Copy(rest, 1, slashPos - 1)) = '' then
          Result := FtXdndPercentDecode(Copy(rest, slashPos, Length(rest) - slashPos + 1));
      end;
    end;
  end
  else if s[1] = '/' then
    Result := s;
end;

function FtXdndLocalPathToUri(const APath: string): string;
var
  p: string;
begin
  p := Trim(APath);
  if p = '' then Exit('');
  if Copy(LowerCase(p), 1, 7) = 'file://' then
    Exit(p);
  if p[1] <> '/' then
    p := ExpandFileName(p);
  Result := 'file://' + FtXdndPercentEncodePath(p);
end;

function FtXdndParseUriList(const AData: string): TXdndStringArray;
var
  lines: TStringList;
  i: Integer;
  line, localPath: string;
begin
  SetLength(Result, 0);
  if AData = '' then Exit;

  lines := TStringList.Create();
  try
    lines.Text := StringReplace(AData, #13#10, #10, [rfReplaceAll]);
    for i := 0 to lines.Count - 1 do
    begin
      line := Trim(lines[i]);
      if (line = '') or (line[1] = '#') then Continue;
      localPath := FtXdndUriToLocalPath(line);
      if localPath <> '' then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := localPath;
      end;
    end;
  finally
    lines.Free();
  end;
end;

function FtXdndBuildUriList(const APaths: array of string): string;
var
  i: Integer;
  uri: string;
begin
  Result := '';
  for i := 0 to High(APaths) do
  begin
    uri := FtXdndLocalPathToUri(APaths[i]);
    if uri <> '' then
      Result := Result + uri + #13#10;
  end;
end;

function HasMimeToken(const AMimeList, AToken: string): Boolean;
var
  lines: TStringList;
  i: Integer;
begin
  Result := False;
  if (AMimeList = '') or (AToken = '') then Exit;
  lines := TStringList.Create();
  try
    lines.Text := LowerCase(AMimeList);
    for i := 0 to lines.Count - 1 do
      if Trim(lines[i]) = LowerCase(AToken) then
        Exit(True);
  finally
    lines.Free();
  end;
end;

function FtXdndHasUriMime(const AMimeList: string): Boolean;
begin
  Result := HasMimeToken(AMimeList, 'text/uri-list');
end;

function FtXdndHasTextMime(const AMimeList: string): Boolean;
begin
  Result := HasMimeToken(AMimeList, 'text/plain;charset=utf-8') or
            HasMimeToken(AMimeList, 'text/plain') or
            HasMimeToken(AMimeList, 'utf8_string') or
            HasMimeToken(AMimeList, 'string');
end;

function FtXdndResolveActionFromModifiers(AState: Cardinal; APreferredAction: Integer;
                                          AAllowedActions: Integer): Integer;
var
  hasShift, hasCtrl, hasAlt: Boolean;
begin
  hasShift := (AState and FT_KEY_MOD_SHIFT) <> 0;
  hasCtrl  := (AState and FT_KEY_MOD_CONTROL) <> 0;
  hasAlt   := (AState and FT_KEY_MOD_ALT) <> 0;

  if hasAlt then
    Result := FT_DROP_ACTION_ASK
  else if hasCtrl and hasShift then
  begin
    if (AAllowedActions and FT_DND_ALLOW_LINK) <> 0 then
      Result := FT_DROP_ACTION_LINK
    else if (AAllowedActions and FT_DND_ALLOW_COPY) <> 0 then
      Result := FT_DROP_ACTION_COPY
    else
      Result := FT_DROP_ACTION_NONE;
  end
  else if hasCtrl then
  begin
    if (AAllowedActions and FT_DND_ALLOW_COPY) <> 0 then
      Result := FT_DROP_ACTION_COPY
    else
      Result := FT_DROP_ACTION_MOVE;
  end
  else if hasShift then
  begin
    if (AAllowedActions and FT_DND_ALLOW_MOVE) <> 0 then
      Result := FT_DROP_ACTION_MOVE
    else
      Result := FT_DROP_ACTION_COPY;
  end
  else if (APreferredAction <> FT_DROP_ACTION_NONE) then
    Result := APreferredAction
  else if (AAllowedActions and FT_DND_ALLOW_MOVE) <> 0 then
    Result := FT_DROP_ACTION_MOVE
  else if (AAllowedActions and FT_DND_ALLOW_COPY) <> 0 then
    Result := FT_DROP_ACTION_COPY
  else
    Result := FT_DROP_ACTION_NONE;
end;

end.
