unit Ft.Canvas;

// Ft.Canvas
// =========
// Unified 2D graphics canvas abstraction for Floria Toolkit.
// Re-exports TFloriaCanvas, TFloriaCanvasAgg, and TFloriaCanvasGL.

{$mode objfpc}{$H+}

interface

uses
  Math,
  Floria.Font,
  Floria.Canvas,
  Floria.Canvas.Agg,
  Floria.Canvas.GL;

type
  TFtCanvas    = Floria.Canvas.TFloriaCanvas;
  TFtCanvasAgg = Floria.Canvas.Agg.TFloriaCanvasAgg;
  TFtCanvasGL  = Floria.Canvas.GL.TFloriaCanvasGL;
  TFtClipRect  = Floria.Canvas.TFtClipRect;

// Draws intact AText once and overlays clip-masked selection highlights per BiDi run
procedure FtDrawSelectedTextLine(Canvas: TFtCanvas; AX, AY: Double; const AText: string;
                                 AFont: TFtFont; const ALayout: TFloriaTextLayout;
                                 ASelStart, ASelEnd: Integer;
                                 ABoxTop, ABoxHeight, ABoxRadius: Double;
                                 ATextR, ATextG, ATextB, AAccentR, AAccentG, AAccentB: Double);

implementation

procedure FtDrawSelectedTextLine(Canvas: TFtCanvas; AX, AY: Double; const AText: string;
                                 AFont: TFtFont; const ALayout: TFloriaTextLayout;
                                 ASelStart, ASelEnd: Integer;
                                 ABoxTop, ABoxHeight, ABoxRadius: Double;
                                 ATextR, ATextG, ATextB, AAccentR, AAccentG, AAccentB: Double);
var
  Spans: TFloriaTextSpanArray;
  I: Integer;
  BoxX, BoxW: Double;
begin
  if AText = '' then Exit;
  Canvas.DrawText(AX, AY, AText, AFont, ATextR, ATextG, ATextB);
  if ASelEnd <= ASelStart then Exit;

  Spans := FloriaLayoutGetSelectionSpans(ALayout, ASelStart, ASelEnd);
  for I := 0 to High(Spans) do
  begin
    BoxX := AX + Spans[I].Left;
    BoxW := Spans[I].Right - Spans[I].Left;
    if BoxW <= 0.0 then Continue;

    Canvas.DrawRoundedRect(BoxX, ABoxTop, BoxW, ABoxHeight, ABoxRadius,
                           AAccentR, AAccentG, AAccentB, 0.85);

    Canvas.PushClipRect(Round(BoxX), Round(ABoxTop), Math.Max(1, Ceil(BoxW)), Ceil(ABoxHeight));
    try
      Canvas.DrawText(AX, AY, AText, AFont, 1.0, 1.0, 1.0);
    finally
      Canvas.PopClipRect();
    end;
  end;
end;

end.
