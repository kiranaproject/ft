unit Ft.Widget.TextInputs;

{$mode objfpc}{$H+}

interface

uses
  ctypes, SysUtils, Classes, Math, Floria.Canvas.Agg, Ft.Canvas, Floria.Font,
  Floria.Unicode.BiDi, Floria.Text.HarfBuzz,
  Ft.Widget, Ft.Theme, Ft.Window,
  Ft.Widget.ScrollBars, Ft.Widget.Containers, Ft.Widget.Menus, Ft.Css;

type
  TFtTextInputChangeCallback = procedure(Sender: Pointer; Text: PChar; UserData: Pointer); cdecl;
  TFtTextInputSubmitCallback = procedure(Sender: Pointer; Text: PChar; UserData: Pointer); cdecl;

  TFtTextInput = class(TFtContainer)
  private
    FText: string;
    FPlaceholder: string;
    FCursorPos: Integer;     { 0-indexed char offset }
    FCaretUpstream: Boolean; { Visual affinity at BiDi run boundary }
    FSelAnchor: Integer;     { Selection start char offset }
    FSelCursor: Integer;     { Selection end char offset }
    FScrollOffset: Double;   { Horizontal scroll in pixels }
    FReadOnly: Boolean;
    FIsPassword: Boolean;
    FIsDragging: Boolean;
    FLastClickTime: QWord;
    FClickCount: Integer;

    FDefaultMenu: TFtContextMenu;
    FItemSelectAll: TFtMenuItem;
    FItemCut: TFtMenuItem;
    FItemCopy: TFtMenuItem;
    FItemPaste: TFtMenuItem;
    FItemDelete: TFtMenuItem;

    FOnChange: TFtTextInputChangeCallback;
    FOnSubmit: TFtTextInputSubmitCallback;

    procedure SetText(const AValue: string);
    procedure SetPlaceholder(const AValue: string);
    procedure SetIsPassword(AValue: Boolean);
    function GetResolvedFont(): TFtFont;
    function GetDisplayText(): string;
    function GetDisplayLayout(): TFloriaTextLayout;
    function GetLineOriginX(const ALayout: TFloriaTextLayout): Double;
    function HitTestCharWithAffinity(AX: Integer; out AUpstream: Boolean): Integer;
    procedure EnsureCursorVisible();
    procedure CreateDefaultMenu();
    procedure UpdateDefaultMenu();
  protected
    procedure DrawContent(Canvas: TFtCanvas); override;
    function GetContextMenu(): TFtWidget; override;
  public
    constructor Create(AParent: TFtWidget; const AText: string = ''); reintroduce;
    destructor Destroy(); override;

    function CharCount(): Integer;
    function CharByteOffset(ACharIdx: Integer): Integer;
    function SubStrChars(ACharStart, ACharLen: Integer): string;
    function HitTestChar(AX: Integer): Integer;

    function GetCursor(): Integer; override;
    procedure MouseDown(AX, AY: Integer; AButton: Integer); override;
    procedure MouseMove(AX, AY: Integer); override;
    procedure MouseUp(AX, AY: Integer; AButton: Integer); override;
    procedure KeyDown(AKeySym: Cardinal; AState: Cardinal; const AChar: string); override;
    procedure LostFocus(); override;

    function GetElementType(): string; override;
    function GetStatePseudoClass(): string; override;
    function GetPreferredWidth(): Integer; override;
    function GetPreferredHeight(): Integer; override;

    function HasSelection(): Boolean;
    function GetSelectedText(): string;
    procedure SelectAll();
    procedure ClearSelection();
    procedure SelectWordAt(ACharIdx: Integer);
    function DeleteSelection(): Boolean;
    procedure DeleteSelectedOrChar();
    procedure InsertText(const AInsert: string);
    procedure SetCursorPos(AValue: Integer);
    procedure CopyToClipboard();
    procedure CutToClipboard();
    procedure PasteFromClipboard();

    property Text: string read FText write SetText;
    property Placeholder: string read FPlaceholder write SetPlaceholder;
    property CursorPos: Integer read FCursorPos write SetCursorPos;
    property SelStart: Integer read FSelAnchor;
    property SelCursor: Integer read FSelCursor;
    property ReadOnly: Boolean read FReadOnly write FReadOnly;
    property IsPassword: Boolean read FIsPassword write SetIsPassword;
    property OnChange: TFtTextInputChangeCallback read FOnChange write FOnChange;
    property OnSubmit: TFtTextInputSubmitCallback read FOnSubmit write FOnSubmit;
  end;

implementation

function GetMilliSeconds(): QWord;
begin
  Result := GetTickCount64();
end;

procedure EntryMenuSelectAllCallback(MenuItem: Pointer; UserData: Pointer); cdecl;
begin
  if Assigned(UserData) and (TObject(UserData) is TFtTextInput) then
    TFtTextInput(UserData).SelectAll();
end;

procedure EntryMenuCutCallback(MenuItem: Pointer; UserData: Pointer); cdecl;
begin
  if Assigned(UserData) and (TObject(UserData) is TFtTextInput) then
    TFtTextInput(UserData).CutToClipboard();
end;

procedure EntryMenuCopyCallback(MenuItem: Pointer; UserData: Pointer); cdecl;
begin
  if Assigned(UserData) and (TObject(UserData) is TFtTextInput) then
    TFtTextInput(UserData).CopyToClipboard();
end;

procedure EntryMenuPasteCallback(MenuItem: Pointer; UserData: Pointer); cdecl;
begin
  if Assigned(UserData) and (TObject(UserData) is TFtTextInput) then
    TFtTextInput(UserData).PasteFromClipboard();
end;

procedure EntryMenuDeleteCallback(MenuItem: Pointer; UserData: Pointer); cdecl;
begin
  if Assigned(UserData) and (TObject(UserData) is TFtTextInput) then
    TFtTextInput(UserData).DeleteSelectedOrChar();
end;

{ TFtTextInput }

constructor TFtTextInput.Create(AParent: TFtWidget; const AText: string = '');
begin
  inherited Create(AParent);
  FFocusable := True;
  FAutoContentSize := False;
  FScrollBarMode := ftsbmNone;
  FPaddingX := 8.0;
  FPaddingY := 4.0;
  FDrawFrame := True;
  FDrawFocusRing := True;
  FBackdropBlur := 0.0;
  FCornerRadius := -1.0;

  FText := AText;
  FPlaceholder := '';
  FCursorPos := Length(AText);
  FSelAnchor := FCursorPos;
  FSelCursor := FCursorPos;
  FScrollOffset := 0.0;
  FReadOnly := False;
  FIsDragging := False;
  FLastClickTime := 0;
  FClickCount := 0;

  FDefaultMenu := nil;
  FItemSelectAll := nil;
  FItemCut := nil;
  FItemCopy := nil;
  FItemPaste := nil;
  FItemDelete := nil;

  FOnChange := nil;
  FOnSubmit := nil;

  Width := 200;
  Height := 34;
end;

destructor TFtTextInput.Destroy();
begin
  if Assigned(FDefaultMenu) then
  begin
    FDefaultMenu.Free();
    FDefaultMenu := nil;
  end;
  inherited Destroy();
end;

function TFtTextInput.CharCount(): Integer;
var
  p: PChar;
  charLen: LongInt;
begin
  Result := 0;
  p := PChar(FText);
  while p^ <> #0 do
  begin
    UTF8CharToUnicode(p, charLen);
    Inc(p, charLen);
    Inc(Result);
  end;
end;

function TFtTextInput.CharByteOffset(ACharIdx: Integer): Integer;
var
  p: PChar;
  charLen: LongInt;
  idx: Integer;
begin
  if ACharIdx <= 0 then Exit(1);
  idx := 0;
  p := PChar(FText);
  while (p^ <> #0) and (idx < ACharIdx) do
  begin
    UTF8CharToUnicode(p, charLen);
    Inc(p, charLen);
    Inc(idx);
  end;
  Result := (p - PChar(FText)) + 1;
end;

function TFtTextInput.SubStrChars(ACharStart, ACharLen: Integer): string;
var
  bStart, bEnd: Integer;
begin
  if ACharLen <= 0 then Exit('');
  bStart := CharByteOffset(ACharStart);
  bEnd := CharByteOffset(ACharStart + ACharLen);
  Result := Copy(FText, bStart, bEnd - bStart);
end;

procedure TFtTextInput.SetText(const AValue: string);
begin
  if FText = AValue then Exit;
  FText := AValue;
  FCursorPos := CharCount();
  FCaretUpstream := False;
  FSelAnchor := FCursorPos;
  FSelCursor := FCursorPos;
  EnsureCursorVisible();
  Invalidate();
  if Assigned(FOnChange) then
    FOnChange(Self, PChar(FText), FUserData);
end;

procedure TFtTextInput.SetCursorPos(AValue: Integer);
var
  cnt: Integer;
begin
  cnt := CharCount();
  if AValue < 0 then AValue := 0;
  if AValue > cnt then AValue := cnt;
  if FCursorPos <> AValue then
  begin
    FCursorPos := AValue;
    FCaretUpstream := False;
    FSelAnchor := FCursorPos;
    FSelCursor := FCursorPos;
    EnsureCursorVisible();
    Invalidate();
  end;
end;

procedure TFtTextInput.SetPlaceholder(const AValue: string);
begin
  if FPlaceholder <> AValue then
  begin
    FPlaceholder := AValue;
    Invalidate();
  end;
end;

procedure TFtTextInput.SetIsPassword(AValue: Boolean);
begin
  if FIsPassword <> AValue then
  begin
    FIsPassword := AValue;
    EnsureCursorVisible();
    Invalidate();
  end;
end;

function TFtTextInput.GetDisplayText(): string;
var
  i, cnt: Integer;
begin
  if not FIsPassword then
    Exit(FText);
  cnt := CharCount();
  Result := '';
  for i := 1 to cnt do
    Result := Result + #$E2#$80#$A2;
end;

function TFtTextInput.GetResolvedFont(): TFtFont;
begin
  Result := GetFont();
  if not Assigned(Result) then
    Result := FtGetSystemFont();
end;

function TFtTextInput.GetDisplayLayout(): TFloriaTextLayout;
var
  AFont: TFtFont;
  baseDir: TFloriaBiDiBaseDir;
begin
  AFont := GetResolvedFont();
  if FIsPassword then
    baseDir := fbbLTR
  else
    baseDir := fbbAuto;
  Result := AFont.GetTextLayout(GetDisplayText(), baseDir);
end;

function TFtTextInput.GetLineOriginX(const ALayout: TFloriaTextLayout): Double;
var
  cx, cy, visW, ch: Double;
begin
  GetClientRect(cx, cy, visW, ch);
  if (not FIsPassword) and (ALayout.DetectedDir = fbdRTL) and (ALayout.TotalWidth <= visW) then
    Result := cx + visW - ALayout.TotalWidth
  else
    Result := cx - FScrollOffset;
end;

procedure TFtTextInput.EnsureCursorVisible();
var
  layout: TFloriaTextLayout;
  curX, visW, cx, cy, ch: Double;
begin
  GetClientRect(cx, cy, visW, ch);
  if visW <= 10.0 then Exit;

  layout := GetDisplayLayout();
  if (not FIsPassword) and (layout.DetectedDir = fbdRTL) and (layout.TotalWidth <= visW) then
  begin
    FScrollOffset := 0.0;
    Exit;
  end;

  curX := FloriaLayoutGetCaretX(layout, FCursorPos, FCaretUpstream);
  if curX - FScrollOffset < 0.0 then
    FScrollOffset := curX
  else if curX + 4.0 - FScrollOffset > visW then
    FScrollOffset := curX + 4.0 - visW;

  if FScrollOffset < 0.0 then
    FScrollOffset := 0.0;
end;

function TFtTextInput.HitTestCharWithAffinity(AX: Integer; out AUpstream: Boolean): Integer;
var
  layout: TFloriaTextLayout;
  originX: Double;
begin
  AUpstream := False;
  if CharCount() = 0 then Exit(0);
  layout := GetDisplayLayout();
  originX := GetLineOriginX(layout);
  Result := FloriaLayoutHitTest(layout, AX - originX, AUpstream);
end;

function TFtTextInput.HitTestChar(AX: Integer): Integer;
var
  dummyUpstream: Boolean;
begin
  Result := HitTestCharWithAffinity(AX, dummyUpstream);
end;

function TFtTextInput.GetCursor(): Integer;
begin
  Result := 1; { I-Beam }
end;

function TFtTextInput.HasSelection(): Boolean;
begin
  Result := FSelAnchor <> FSelCursor;
end;

function TFtTextInput.GetSelectedText(): string;
var
  sMin, sMax: Integer;
begin
  if FIsPassword or not HasSelection() then Exit('');
  sMin := Math.Min(FSelAnchor, FSelCursor);
  sMax := Math.Max(FSelAnchor, FSelCursor);
  Result := SubStrChars(sMin, sMax - sMin);
end;

procedure TFtTextInput.SelectAll();
begin
  FSelAnchor := 0;
  FSelCursor := CharCount();
  FCursorPos := FSelCursor;
  EnsureCursorVisible();
  Invalidate();
end;

procedure TFtTextInput.ClearSelection();
begin
  if HasSelection() then
  begin
    FSelAnchor := FCursorPos;
    FSelCursor := FCursorPos;
    Invalidate();
  end;
end;

procedure TFtTextInput.SelectWordAt(ACharIdx: Integer);
var
  CPs: array of Cardinal;
  P: PChar;
  CP: Cardinal;
  cnt, wStart, wEnd: Integer;
  isSep: Boolean;
begin
  cnt := CharCount();
  if cnt = 0 then
  begin
    FSelAnchor := 0;
    FSelCursor := 0;
    FCursorPos := 0;
    FCaretUpstream := False;
    Exit;
  end;
  if FIsPassword then
  begin
    SelectAll();
    Exit;
  end;

  SetLength(CPs, cnt);
  P := PChar(FText);
  wStart := 0;
  while (wStart < cnt) and FloriaUTF8NextChar(P, CP) do
  begin
    CPs[wStart] := CP;
    Inc(wStart);
  end;
  cnt := wStart;
  if cnt = 0 then Exit;

  if ACharIdx >= cnt then ACharIdx := cnt - 1;
  if ACharIdx < 0 then ACharIdx := 0;

  isSep := TFloriaBiDi.IsWordSeparator(CPs[ACharIdx]);

  wStart := ACharIdx;
  while (wStart > 0) and (isSep = TFloriaBiDi.IsWordSeparator(CPs[wStart - 1])) do
    Dec(wStart);

  wEnd := ACharIdx + 1;
  while (wEnd < cnt) and (isSep = TFloriaBiDi.IsWordSeparator(CPs[wEnd])) do
    Inc(wEnd);

  FSelAnchor := wStart;
  FSelCursor := wEnd;
  FCursorPos := wEnd;
  FCaretUpstream := True;
end;

function TFtTextInput.DeleteSelection(): Boolean;
var
  sMin, sMax, bMin, bMax: Integer;
begin
  Result := False;
  if FReadOnly or (not HasSelection()) then Exit;

  sMin := Math.Min(FSelAnchor, FSelCursor);
  sMax := Math.Max(FSelAnchor, FSelCursor);
  bMin := CharByteOffset(sMin);
  bMax := CharByteOffset(sMax);

  Delete(FText, bMin, bMax - bMin);
  FCursorPos := sMin;
  FSelAnchor := sMin;
  FSelCursor := sMin;
  EnsureCursorVisible();
  Invalidate();
  if Assigned(FOnChange) then
    FOnChange(Self, PChar(FText), FUserData);
  Result := True;
end;

procedure TFtTextInput.InsertText(const AInsert: string);
var
  bPos: Integer;
  insLenChars: Integer;
  p: PChar;
  cLen: LongInt;
begin
  if FReadOnly or (AInsert = '') then Exit;
  DeleteSelection();

  bPos := CharByteOffset(FCursorPos);
  Insert(AInsert, FText, bPos);

  insLenChars := 0;
  p := PChar(AInsert);
  while p^ <> #0 do
  begin
    UTF8CharToUnicode(p, cLen);
    Inc(p, cLen);
    Inc(insLenChars);
  end;

  Inc(FCursorPos, insLenChars);
  FSelAnchor := FCursorPos;
  FSelCursor := FCursorPos;
  EnsureCursorVisible();
  Invalidate();
  if Assigned(FOnChange) then
    FOnChange(Self, PChar(FText), FUserData);
end;

procedure TFtTextInput.CopyToClipboard();
var
  sel: string;
begin
  sel := GetSelectedText();
  if sel <> '' then
    FtSetClipboardText(sel);
end;

procedure TFtTextInput.CutToClipboard();
begin
  if FReadOnly then Exit;
  CopyToClipboard();
  DeleteSelection();
end;

procedure TFtTextInput.PasteFromClipboard();
var
  clip: string;
begin
  if FReadOnly then Exit;
  clip := FtGetClipboardText();
  if clip <> '' then
    InsertText(clip);
end;

procedure TFtTextInput.CreateDefaultMenu();
begin
  if Assigned(FDefaultMenu) then Exit;
  FDefaultMenu := TFtContextMenu.Create(Self);
  FItemSelectAll := FDefaultMenu.AddItem('Select All', @EntryMenuSelectAllCallback, Pointer(Self));
  FItemSelectAll.Shortcut := 'Ctrl+A';
  FDefaultMenu.AddSeparator();
  FItemCut := FDefaultMenu.AddItem('Cut', @EntryMenuCutCallback, Pointer(Self));
  FItemCut.Shortcut := 'Ctrl+X';
  FItemCopy := FDefaultMenu.AddItem('Copy', @EntryMenuCopyCallback, Pointer(Self));
  FItemCopy.Shortcut := 'Ctrl+C';
  FItemPaste := FDefaultMenu.AddItem('Paste', @EntryMenuPasteCallback, Pointer(Self));
  FItemPaste.Shortcut := 'Ctrl+V';
  FItemDelete := FDefaultMenu.AddItem('Delete', @EntryMenuDeleteCallback, Pointer(Self));
  FItemDelete.Shortcut := 'Del';
end;

procedure TFtTextInput.UpdateDefaultMenu();
var
  hasSel: Boolean;
begin
  if not Assigned(FDefaultMenu) then Exit;
  hasSel := HasSelection();
  FItemSelectAll.Enabled := (CharCount() > 0);
  if FReadOnly then
  begin
    FItemCut.Enabled := False;
    FItemCopy.Enabled := hasSel and not FIsPassword;
    FItemPaste.Enabled := False;
    FItemDelete.Enabled := False;
  end
  else
  begin
    FItemCut.Enabled := hasSel and not FIsPassword;
    FItemCopy.Enabled := hasSel and not FIsPassword;
    FItemPaste.Enabled := (FtGetClipboardText() <> '');
    FItemDelete.Enabled := hasSel or (FCursorPos < CharCount());
  end;
end;

function TFtTextInput.GetContextMenu(): TFtWidget;
begin
  if Assigned(FContextMenu) then
    Exit(FContextMenu);
  if not Assigned(FDefaultMenu) then
    CreateDefaultMenu();
  UpdateDefaultMenu();
  Result := FDefaultMenu;
end;

procedure TFtTextInput.DeleteSelectedOrChar();
var
  cnt, nextPos: Integer;
  layout: TFloriaTextLayout;
begin
  if FReadOnly then Exit;
  cnt := CharCount();
  if not DeleteSelection() then
  begin
    if FCursorPos < cnt then
    begin
      layout := GetDisplayLayout();
      nextPos := FloriaLayoutStepClusterPos(layout, FCursorPos, True);
      FSelAnchor := FCursorPos;
      FSelCursor := nextPos;
      DeleteSelection();
    end;
  end;
end;

procedure TFtTextInput.MouseDown(AX, AY: Integer; AButton: Integer);
var
  nowTime: QWord;
  clickChar, sMin, sMax: Integer;
  upAff: Boolean;
begin
  if (AButton in [4, 5, 6, 7]) and Assigned(Parent) then
    Parent.MouseDown(AX, AY, AButton);
  if AButton = 3 then
  begin
    SetFocus();
    clickChar := HitTestCharWithAffinity(AX, upAff);
    sMin := Math.Min(FSelAnchor, FSelCursor);
    sMax := Math.Max(FSelAnchor, FSelCursor);
    if not (HasSelection() and (clickChar >= sMin) and (clickChar <= sMax)) then
    begin
      FCursorPos := clickChar;
      FCaretUpstream := upAff;
      FSelAnchor := FCursorPos;
      FSelCursor := FCursorPos;
      EnsureCursorVisible();
      Invalidate();
    end;
    Exit;
  end;

  if AButton <> 1 then Exit;
  SetFocus();

  nowTime := GetMilliSeconds();
  if (nowTime - FLastClickTime) < 350 then
    Inc(FClickCount)
  else
    FClickCount := 1;
  FLastClickTime := nowTime;

  if FClickCount = 1 then
  begin
    FCursorPos := HitTestCharWithAffinity(AX, FCaretUpstream);
    FSelAnchor := FCursorPos;
    FSelCursor := FCursorPos;
    FIsDragging := True;
  end
  else if FClickCount = 2 then
  begin
    FCursorPos := HitTestCharWithAffinity(AX, FCaretUpstream);
    SelectWordAt(FCursorPos);
    FIsDragging := False;
  end
  else if FClickCount >= 3 then
  begin
    SelectAll();
    FIsDragging := False;
  end;

  EnsureCursorVisible();
  Invalidate();
end;

procedure TFtTextInput.MouseMove(AX, AY: Integer);
begin
  inherited MouseMove(AX, AY);
  if FIsDragging then
  begin
    FSelCursor := HitTestCharWithAffinity(AX, FCaretUpstream);
    FCursorPos := FSelCursor;
    EnsureCursorVisible();
    Invalidate();
  end;
end;

procedure TFtTextInput.MouseUp(AX, AY: Integer; AButton: Integer);
begin
  inherited MouseUp(AX, AY, AButton);
  if AButton = 1 then
  begin
    FIsDragging := False;
    if HasSelection() then
      FtClaimPrimarySelection(GetSelectedText());
  end;
end;

procedure TFtTextInput.KeyDown(AKeySym: Cardinal; AState: Cardinal; const AChar: string);
const
  ShiftMask = 1;
  ControlMask = 4;
var
  hasShift, hasCtrl: Boolean;
  cnt, prevPos, newPos, selMin, selMax: Integer;
  newUp: Boolean;
  layout: TFloriaTextLayout;
  spans: TFloriaTextSpanArray;
begin
  inherited KeyDown(AKeySym, AState, AChar);

  hasShift := (AState and ShiftMask) <> 0;
  hasCtrl := (AState and ControlMask) <> 0;
  cnt := CharCount();

  // Ctrl+A: Select All
  if hasCtrl and ((AKeySym = $61) or (AKeySym = $41)) then
  begin
    SelectAll();
  end
  // Ctrl+C: Copy
  else if hasCtrl and ((AKeySym = $63) or (AKeySym = $43)) then
  begin
    CopyToClipboard();
  end
  // Ctrl+X: Cut
  else if hasCtrl and ((AKeySym = $78) or (AKeySym = $58)) then
  begin
    CutToClipboard();
  end
  // Ctrl+V: Paste
  else if hasCtrl and ((AKeySym = $76) or (AKeySym = $56)) then
  begin
    PasteFromClipboard();
  end
  // Return / Enter ($FF0D / $FF8D): Submit
  else if (AKeySym = $FF0D) or (AKeySym = $FF8D) then
  begin
    if Assigned(FOnSubmit) then
      FOnSubmit(Self, PChar(FText), FUserData);
  end
  // BackSpace ($FF08)
  else if (AKeySym = $FF08) then
  begin
    if not FReadOnly then
    begin
      if not DeleteSelection() then
      begin
        if FCursorPos > 0 then
        begin
          layout := GetDisplayLayout();
          prevPos := FloriaLayoutStepClusterPos(layout, FCursorPos, False);
          FSelAnchor := prevPos;
          FSelCursor := FCursorPos;
          DeleteSelection();
        end;
      end;
      FCaretUpstream := False;
    end;
  end
  // Delete ($FFFF)
  else if (AKeySym = $FFFF) then
  begin
    if not FReadOnly then
    begin
      DeleteSelectedOrChar();
      FCaretUpstream := False;
    end;
  end
  // Left Arrow ($FF51) - visual left
  else if (AKeySym = $FF51) then
  begin
    layout := GetDisplayLayout();
    if hasShift then
    begin
      FloriaLayoutVisualStep(layout, FCursorPos, FCaretUpstream, -1, newPos, newUp);
      FCursorPos := newPos;
      FCaretUpstream := newUp;
      FSelCursor := FCursorPos;
    end
    else
    begin
      if HasSelection() then
      begin
        selMin := Math.Min(FSelAnchor, FSelCursor);
        selMax := Math.Max(FSelAnchor, FSelCursor);
        spans := FloriaLayoutGetSelectionSpans(layout, selMin, selMax);
        if Length(spans) > 0 then
          FCursorPos := FloriaLayoutHitTest(layout, spans[0].Left + 0.01, FCaretUpstream)
        else
          FCursorPos := selMin;
      end
      else
      begin
        FloriaLayoutVisualStep(layout, FCursorPos, FCaretUpstream, -1, newPos, newUp);
        FCursorPos := newPos;
        FCaretUpstream := newUp;
      end;
      FSelAnchor := FCursorPos;
      FSelCursor := FCursorPos;
    end;
    EnsureCursorVisible();
    Invalidate();
  end
  // Right Arrow ($FF53) - visual right
  else if (AKeySym = $FF53) then
  begin
    layout := GetDisplayLayout();
    if hasShift then
    begin
      FloriaLayoutVisualStep(layout, FCursorPos, FCaretUpstream, 1, newPos, newUp);
      FCursorPos := newPos;
      FCaretUpstream := newUp;
      FSelCursor := FCursorPos;
    end
    else
    begin
      if HasSelection() then
      begin
        selMin := Math.Min(FSelAnchor, FSelCursor);
        selMax := Math.Max(FSelAnchor, FSelCursor);
        spans := FloriaLayoutGetSelectionSpans(layout, selMin, selMax);
        if Length(spans) > 0 then
          FCursorPos := FloriaLayoutHitTest(layout, spans[High(spans)].Right - 0.01, FCaretUpstream)
        else
          FCursorPos := selMax;
      end
      else
      begin
        FloriaLayoutVisualStep(layout, FCursorPos, FCaretUpstream, 1, newPos, newUp);
        FCursorPos := newPos;
        FCaretUpstream := newUp;
      end;
      FSelAnchor := FCursorPos;
      FSelCursor := FCursorPos;
    end;
    EnsureCursorVisible();
    Invalidate();
  end
  // Home ($FF50)
  else if (AKeySym = $FF50) then
  begin
    FCursorPos := 0;
    FCaretUpstream := False;
    if hasShift then
      FSelCursor := FCursorPos
    else
    begin
      FSelAnchor := FCursorPos;
      FSelCursor := FCursorPos;
    end;
    EnsureCursorVisible();
    Invalidate();
  end
  // End ($FF57)
  else if (AKeySym = $FF57) then
  begin
    FCursorPos := cnt;
    FCaretUpstream := True;
    if hasShift then
      FSelCursor := FCursorPos
    else
    begin
      FSelAnchor := FCursorPos;
      FSelCursor := FCursorPos;
    end;
    EnsureCursorVisible();
    Invalidate();
  end
  // Escape ($FF1B)
  else if (AKeySym = $FF1B) then
  begin
    if HasSelection() then
      ClearSelection()
    else
      KillFocus();
  end
  // Printable text character input
  else if (AChar <> '') and (AChar[1] >= #32) and not hasCtrl then
  begin
    if not FReadOnly then
      InsertText(AChar);
  end;
end;

function TFtTextInput.GetElementType(): string;
begin
  Result := 'textinput';
end;

function TFtTextInput.GetStatePseudoClass(): string;
begin
  if not FEnabled then
    Result := ':disabled'
  else if FReadOnly then
    Result := ':read-only'
  else if FFocused then
    Result := ':focus'
  else
    Result := '';
end;

function TFtTextInput.GetPreferredWidth(): Integer;
begin
  if FPreferredWidth > 0 then Exit(FPreferredWidth);
  Result := 160;
end;

function TFtTextInput.GetPreferredHeight(): Integer;
var
  fnt: TFtFont;
begin
  if FPreferredHeight > 0 then Exit(FPreferredHeight);
  fnt := GetFont();
  if Assigned(fnt) then
    Result := Max(28, Round(fnt.Size * 1.5) + 12)
  else
    Result := 32;
end;

procedure TFtTextInput.LostFocus();
begin
  ClearSelection();
  inherited LostFocus();
end;

procedure TFtTextInput.DrawContent(Canvas: TFtCanvas);
var
  AFont: TFtFont;
  textX, textY, caretX, caretY, caretH: Double;
  cx, cy, visW, ch: Double;
  curTheme: TFtTheme;
  textCol, accentCol, placeCol: TFtRgbColor;
  cnt, selMin, selMax: Integer;
  st: TFtWidgetStyle;
  layout, plLayout: TFloriaTextLayout;
  dispText: string;
  selBoxY, selBoxH, plX: Double;
begin
  curTheme := FtGetTheme();
  st := GetResolvedStyle();
  AFont := GetResolvedFont();

  GetClientRect(cx, cy, visW, ch);
  textY := Y + (Height / 2.0) + (AFont.Ascent - AFont.Descent) / 2.0;

  if st.HasTextColor then
    textCol := MakeRgbColor(st.TextColor.R, st.TextColor.G, st.TextColor.B)
  else
    textCol := curTheme.GetTextColor();

  if st.HasBorderColor and FFocused then
    accentCol := MakeRgbColor(st.BorderColor.R, st.BorderColor.G, st.BorderColor.B)
  else
    accentCol := curTheme.GetAccentColor();

  placeCol := curTheme.GetInputPlaceholderColor();

  cnt := CharCount();
  dispText := GetDisplayText();
  layout := GetDisplayLayout();
  textX := GetLineOriginX(layout);

  Canvas.PushClipRect(Round(cx - 2.0), Round(Y), Round(visW + 4.0), Round(Height));
  try
    // Draw placeholder if text is empty
    if (cnt = 0) and (FPlaceholder <> '') then
    begin
      plLayout := AFont.GetTextLayout(FPlaceholder, fbbAuto);
      if (plLayout.DetectedDir = fbdRTL) and (plLayout.TotalWidth <= visW) then
        plX := cx + visW - plLayout.TotalWidth
      else
        plX := cx;
      Canvas.DrawText(plX, textY, FPlaceholder, AFont, placeCol.R, placeCol.G, placeCol.B);
    end;

    // Draw full intact line + per-run clip-masked selection highlight
    if HasSelection() and (cnt > 0) then
    begin
      selMin := Math.Min(FSelAnchor, FSelCursor);
      selMax := Math.Max(FSelAnchor, FSelCursor);
      selBoxY := textY - AFont.Ascent - 1.0;
      selBoxH := AFont.Ascent + AFont.Descent + 2.0;
      FtDrawSelectedTextLine(Canvas, textX, textY, dispText, AFont, layout,
                             selMin, selMax, selBoxY, selBoxH, 1.5,
                             textCol.R, textCol.G, textCol.B,
                             accentCol.R, accentCol.G, accentCol.B);
    end
    else if cnt > 0 then
    begin
      Canvas.DrawText(textX, textY, dispText, AFont, textCol.R, textCol.G, textCol.B);
    end;

    // Draw caret if focused
    if FFocused then
    begin
      caretH := AFont.Ascent + AFont.Descent + 2.0;
      caretY := Y + (Height - caretH) / 2.0;
      caretX := textX + FloriaLayoutGetCaretX(layout, FCursorPos, FCaretUpstream);
      Canvas.DrawRoundedRect(caretX, caretY, 1.8, caretH, 0.5, accentCol.R, accentCol.G, accentCol.B, 1.0);
    end;
  finally
    Canvas.PopClipRect();
  end;
end;

end.
