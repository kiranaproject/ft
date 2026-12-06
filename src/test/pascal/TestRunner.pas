program TestRunner;

{$mode objfpc}{$H+}

uses
  ctypes, Classes, SysUtils, Math, Types, fpcunit, testregistry, consoletestrunner,
  Floria.XCB,
  Floria.SVG.DOM,
  Floria.SVG.Parser,
  Ft.Css, Floria.Image.Core, Floria.Image.BMP, Floria.Image.PNG, Floria.Image.GIF, Floria.Image.JPEG, Floria.Image.WebP, Floria.Image.Blur,
  Ft.Canvas, Floria.Canvas, Floria.Canvas.CPU, Floria.Canvas.GL, Floria.GL, Floria.SVG.Rasterizer,
  Floria.Text.HarfBuzz, Floria.Unicode.BiDi,
  Ft.Widget, Ft.Widget.Containers, Ft.Widget.Images, Ft.Widget.ScrollBars,
  Ft.Widget.Tabs, Ft.Widget.Splitters, Ft.Widget.TreeViews, Ft.Widget.Tables, Ft.Widget.IconViews,
  Ft.Widget.Texts, Ft.Widget.Buttons, Ft.Widget.TextInputs, Ft.Widget.TextAreas,
  Ft.Widget.Switches, Ft.Widget.Selectors, Ft.Widget.PathBars, Ft.Widget.UrlBars, Ft.Widget.Menus, Ft.Window,
  Ft.Backend.X11, Ft.Backend.EGL, Floria.EGL, Ft.Theme, Floria.Font, Ft.Icons, Ft.Widget.Layouts,
  Ft.Dialogs, Ft.Widget.DrawingAreas, Ft.Widget.Rulers, Ft.Widget.Scrubbers, Ft.Camera, Ft.Xdnd;

type
  TFtCreativeFoundationsTest = class(TTestCase)
  published
    procedure TestCamera2DWorldScreenRoundtrip();
    procedure TestCamera2DZoomAtPivot();
    procedure TestCamera2DFitRect();
    procedure TestDrawingAreaEvents();
    procedure TestDrawingAreaMouseWheel();
    procedure TestRulerTickingAndUnits();
    procedure TestNumberScrubberClampingAndStep();
    procedure TestRulerVerticalRotatedText();
  end;

  TFtDialogsTest = class(TTestCase)
  published
    procedure TestMessageDialogProperties();
    procedure TestMessageDialogVerificationCheckbox();
    procedure TestMessageDialogCustomButtons();
    procedure TestMessageDialogDetails();
    procedure TestCheckBoxPreferredSizes();
    procedure TestWidgetTag();
    procedure TestFileDialogLayoutAndSidebar();
    procedure TestFileDialogSortingAndFiltering();
    procedure TestFileDialogShortcutsAndViewSwitch();
  end;

  TFtLayoutsTest = class(TTestCase)
  published
    procedure TestHBoxFixedWithGap();
    procedure TestHBoxFlexGrow();
    procedure TestVBoxStackingAndStretch();
    procedure TestJustifyContentCenterAndEnd();
    procedure TestSpacer();
    procedure TestWindowRootLayoutReflow();
    procedure TestHBoxFlexWrap();
    procedure TestHBoxFlexWrapReverse();
    procedure TestCssFlexboxProperties();
    procedure TestFlexSplitter();
    procedure TestGrid2DLayout();
    procedure TestFormGrid();
    procedure TestSizeGroup();
    procedure TestFlexboxCrushAndRecovery();
    procedure TestFloatingBarAnchoringAndReflow();
  end;

  TFtIconsTest = class(TTestCase)
  published
    procedure TestDefaultIconsExist();
    procedure TestMonochromeDarkModeAdaptation();
    procedure TestCustomIconRegistration();
    procedure TestIconBitmapRendering();
    procedure TestFileTypeIconsExistAndRender();
    procedure TestStaticResourceVariantsAndEmbedding();
  end;

  TFtDesktopWidgetsTest = class(TTestCase)
  published
    procedure TestNotebook();
    procedure TestNotebookScrollingAndConstraints();
    procedure TestSplitter();
    procedure TestTreeView();
    procedure TestTable();
    procedure TestTableMultiSelect();
    procedure TestTableColumnResizeAndHints();
    procedure TestTableScrollToBottomReachesLastRow();
    procedure TestDynamicContainerRenderArea();
    procedure TestCanvasRoundedRectClipping();
    procedure TestWindowButton();
    procedure TestSwitch();
    procedure TestHints();
    procedure TestTextWordWrapAndClipping();
    procedure TestButtonIconAndCustomDrawing();
    procedure TestButtonTextOverflowAndEllipsis();
    procedure TestButtonAlignment();
    procedure TestPathBar();
    procedure TestUrlEntry();
    procedure TestEntryCursorPositionAndSetTextPreservation();
    procedure TestFrostedGlassBackdropBlurInvalidation();
    procedure TestContainerVsPanelDefaults();
    procedure TestWidgetVisibilityAndShowing();
    procedure TestIconViewLayoutAndItems();
    procedure TestIconViewScrollToBottomReachesLastRow();
    procedure TestIconViewSelectionAndMarquee();
    procedure TestIconViewJapaneseCJKWrap();
    procedure TestSegmentedControl();
    procedure TestPopupMenuCanvasRendering();
  end;

  TFtSvgTest = class(TTestCase)
  published
    procedure TestSVGRasterizeRect();
    procedure TestSVGRasterizeCircle();
    procedure TestSVGRasterizePath();
    procedure TestSVGRasterizeUseAndGroup();
    procedure TestBitmapCreateFromSVG();
    procedure TestImageWidgetLoadSVG();
    procedure TestImageWidgetLoadPNG();
    procedure TestImageWidgetLoadWebP();
    procedure TestImageWidgetLoadAnimatedGIF();
    procedure TestImageWidgetLoadAnimatedPNG();
    procedure TestImageWidgetLoadAnimatedSVG();
    procedure TestImageWidgetAnimationPlaybackControls();
    procedure TestImageWidgetDrawAnimation();
    procedure TestSVGRasterizeLinearGradient();
    procedure TestSVGRasterizeRadialGradient();
  end;
  TFtCssTest = class(TTestCase)
  published
    procedure TestColorParsing();
    procedure TestLengthParsing();
    procedure TestOpacityParsing();
    procedure TestTransitionParsing();
    procedure TestStyleSheetResolving();
    procedure TestPseudoClassResolving();
    procedure TestSpecificityAndInlineStyle();
    procedure TestRootPseudoClassResolving();
    procedure TestCssVariablesAndCustomProperties();
    procedure TestDefaultThemeWithRootVariables();
    procedure TestAmamizuLiquidGlassTheme();
  end;

  TFtEGLBackendTest = class(TTestCase)
  private
    FGLDrawCalled: Boolean;
    procedure HandleGLDraw(Sender: TObject; AWidth, AHeight: Integer);
  published
    procedure TestEGLAvailability();
    procedure TestEGLWindowCreation();
    procedure TestEnableEGLBackend();
    procedure TestEGLWindowRepaintAndResize();
    procedure TestCustomGLDraw();
    procedure TestSharedEGLContextAcrossWindows();
  end;

  TFtWindowModalTest = class(TTestCase)
  published
    procedure TestModalProperty();
    procedure TestBringToFront();
    procedure TestModalShowAndResult();
    procedure TestWindowTypeDialog();
    procedure TestExtendedClientArea();
  end;

  // A window style's border radius must actually round the background. Before this,
  // the window paint path filled a plain rectangle and ignored the radius entirely,
  // which is why a dock styled with `border-radius` still came out square.
  TFtWindowBackgroundRadiusTest = class(TTestCase)
  published
    procedure TestRoundedBackgroundLeavesCornersUnpainted();
    procedure TestSquareBackgroundCoversCorners();
    procedure TestWindowPaintHonoursStyleRadius();
    procedure TestInputShapeFollowsResize();
    procedure TestEglWindowInputShapeFollowsResize();
    procedure TestFocusRingDrawsNothing();
    procedure TestFocusPseudoClassAppliesStyle();
  end;

  // The input region a rounded window is shaped to. With the corners excluded,
  // clicks there fall through to whatever is behind the window.
  TFtPopupDismissTest = class(TTestCase)
  published
    procedure TestDismissNotifiesAndReleasesTheGrab();
    procedure TestTheHandlerRunsAfterTheGrabIsReleased();
    procedure TestDestroyingThePopupClearsTheGrabOwner();
    procedure TestNonMenuPopupChildReceivesClicks();
    procedure TestOutsideClickDismissesANonMenuPopup();
    procedure TestClickInsideANonMenuPopupDoesNotDismiss();
    procedure TestGrabBeforeMappingIsDeferredUntilViewable();
  end;

  TFtRoundedInputRegionTest = class(TTestCase)
  published
    procedure TestNoRadiusProducesNoRects();
    procedure TestRectsStayInsideTheWindow();
    procedure TestCornersAreExcludedAndCentreIsIncluded();
    procedure TestRadiusIsClampedToHalfTheWindow();
    procedure TestRoundedAreaIsSmallerThanTheRectangle();
  end;

  // Scheduling arithmetic for the low-rate timer (WM-28). Pure functions, so these
  // run without a live main loop or an X server.
  // Regression: X11 function keys must not become text.
  //
  // KeySymToUtf8 treated every keysym >= 160 as a Unicode code point, which
  // includes the whole 0xFF00..0xFFFF range that X11 reserves for function keys.
  // Pressing Shift_L therefore produced U+FFE1 (a fullwidth pound sign) and the
  // arrow keys produced halfwidth katakana, and every text widget inserted them.
  TFtKeySymToTextTest = class(TTestCase)
  published
    procedure TestModifierKeysProduceNoText();
    procedure TestNavigationKeysProduceNoText();
    procedure TestFunctionKeysProduceNoText();
    procedure TestPrintableAsciiStillWorks();
    procedure TestLatin1StillWorks();
    procedure TestUnicodeKeysymStillWorks();
    procedure TestLegacyCyrillicKeysyms();
    procedure TestLegacyGreekKeysyms();
    procedure TestKeySymCaseConversion();
    procedure TestTranslateKeySymWithCapsLock();
    procedure TestEntryInputWithCapsLock();
  end;

  TFtTimerSchedulingTest = class(TTestCase)
  published
    procedure TestDeadlineAdvancesFromPreviousDeadline();
    procedure TestDeadlineResynchronisesWhenFarBehind();
    procedure TestDeadlineDisabledForNonPositiveInterval();
    procedure TestWaitBudgetIsTheSmallerOfFrameAndTimer();
    procedure TestWaitBudgetBlocksForeverWhenNothingScheduled();
    procedure TestWaitBudgetClampsOverrunToZero();
  end;

  TFtCanvasAndShapingTest = class(TTestCase)
  published
    procedure TestCanvasPolymorphicDispatch();
    procedure TestHarfBuzzAndBiDiShaping();
    procedure TestTextWidgetBiDiCaretAndSelection();
    procedure TestTextAreaBiDiCaretAndLines();
    procedure TestBiDiMixedSelectionSpansAndVisualCaret();
    procedure TestEGLWindowGPUCanvasGLMode();
  end;

  TFtXdndTest = class(TTestCase)
  private
    FCancelTabCloseCalled: Boolean;
    procedure HandleTestTabClose(Sender: TObject; TabIndex: Integer; var CanClose: Boolean);
  published
    procedure TestUriListParseAndBuild();
    procedure TestMimeAndModifierActions();
    procedure TestWidgetHitTestAndDropHighlight();
    procedure TestNotebookOnTabCloseCancel();
  end;

  TFtMenuDisabledTest = class(TTestCase)
  published
    procedure TestDisabledMenuColorDiffersInLightAndDark();
    procedure TestDisabledMenuFallbackWithoutDisabledRule();
    procedure TestMenuItemSetEnabledWorks();
  end;

{ TFtIconsTest }

procedure TFtIconsTest.TestDefaultIconsExist();
begin
  AssertTrue('Has folder icon', FtIconManager().HasIcon('folder'));
  AssertTrue('Has file icon', FtIconManager().HasIcon('file'));
  AssertTrue('Has nav-back icon', FtIconManager().HasIcon('nav-back'));
  AssertTrue('Has nav-forward icon', FtIconManager().HasIcon('nav-forward'));
  AssertTrue('Has nav-up icon', FtIconManager().HasIcon('nav-up'));
  AssertTrue('Has new-folder icon', FtIconManager().HasIcon('new-folder'));
  AssertTrue('Has hidden icon', FtIconManager().HasIcon('hidden'));
  AssertTrue('Has place-home icon', FtIconManager().HasIcon('place-home'));
  AssertTrue('Has place-documents icon', FtIconManager().HasIcon('place-documents'));
  AssertTrue('Has place-downloads icon', FtIconManager().HasIcon('place-downloads'));
  AssertTrue('Has settings icon', FtIconManager().HasIcon('settings'));
  AssertTrue('Has gear icon', FtIconManager().HasIcon('gear'));
  AssertTrue('Has search icon', FtIconManager().HasIcon('search'));
  AssertTrue('Has outline-home icon', FtIconManager().HasIcon('outline-home'));
  AssertTrue('Has outline-desktop icon', FtIconManager().HasIcon('outline-desktop'));
  AssertTrue('Has outline-documents icon', FtIconManager().HasIcon('outline-documents'));
  AssertTrue('Has outline-downloads icon', FtIconManager().HasIcon('outline-downloads'));
  AssertTrue('Has outline-pictures icon', FtIconManager().HasIcon('outline-pictures'));
  AssertTrue('Has outline-music icon', FtIconManager().HasIcon('outline-music'));
  AssertTrue('Has outline-drive icon', FtIconManager().HasIcon('outline-drive'));
  AssertTrue('Has outline-folder icon', FtIconManager().HasIcon('outline-folder'));

  { Settings & System Icons }
  AssertTrue('Has wlan icon', FtIconManager().HasIcon('wlan'));
  AssertTrue('Has wifi icon', FtIconManager().HasIcon('wifi'));
  AssertTrue('Has wlan-white icon', FtIconManager().HasIcon('wlan-white'));
  AssertTrue('Has wired icon', FtIconManager().HasIcon('wired'));
  AssertTrue('Has display icon', FtIconManager().HasIcon('display'));
  AssertTrue('Has appearance icon', FtIconManager().HasIcon('appearance'));
  AssertTrue('Has background icon', FtIconManager().HasIcon('background'));
  AssertTrue('Has dock icon', FtIconManager().HasIcon('dock'));
  AssertTrue('Has user icon', FtIconManager().HasIcon('user'));
  AssertTrue('Has language icon', FtIconManager().HasIcon('language'));
  AssertTrue('Has battery icon', FtIconManager().HasIcon('battery'));
  AssertTrue('Has lock icon', FtIconManager().HasIcon('lock'));
  AssertTrue('Has about icon', FtIconManager().HasIcon('about'));
  AssertTrue('Has info-accent icon', FtIconManager().HasIcon('info-accent'));
  AssertTrue('Has about-accent icon', FtIconManager().HasIcon('about-accent'));
  AssertTrue('info-accent light has #3b82f6', Pos('#3b82f6', FtGetIconSvg('info-accent', False)) > 0);
  AssertTrue('info-accent dark has #60a5fa', Pos('#60a5fa', FtGetIconSvg('info-accent', True)) > 0);
  AssertTrue('Has brightness-low icon', FtIconManager().HasIcon('brightness-low'));
  AssertTrue('Has brightness-high icon', FtIconManager().HasIcon('brightness-high'));
  AssertTrue('Has selector icon', FtIconManager().HasIcon('selector'));
  AssertTrue('Has rotate-0 icon', FtIconManager().HasIcon('rotate-0'));
  AssertTrue('Has theme-light icon', FtIconManager().HasIcon('theme-light'));
  AssertTrue('Has theme-dark icon', FtIconManager().HasIcon('theme-dark'));
  AssertTrue('Has battery-bolt icon', FtIconManager().HasIcon('battery-bolt'));
  AssertTrue('Has display-scale icon', FtIconManager().HasIcon('display-scale'));
  AssertTrue('Has distro-logo icon', FtIconManager().HasIcon('distro-logo'));
  AssertTrue('Has samarinda-logo icon', FtIconManager().HasIcon('samarinda-logo'));
  AssertTrue('distro-logo light has #aa0000', Pos('#aa0000', FtGetIconSvg('distro-logo', False)) > 0);
  AssertTrue('distro-logo dark has #ef4444', Pos('#ef4444', FtGetIconSvg('distro-logo', True)) > 0);

  AssertFalse('Does not have invalid icon', FtIconManager().HasIcon('non_existent_icon_xyz'));

  AssertTrue('Folder SVG non-empty', Length(FtGetIconSvg('folder')) > 0);
  AssertTrue('Nav-back SVG non-empty', Length(FtGetIconSvg('nav-back')) > 0);
  AssertTrue('New-folder SVG non-empty', Length(FtGetIconSvg('new-folder')) > 0);
  AssertTrue('Outline-home SVG non-empty', Length(FtGetIconSvg('outline-home')) > 0);
end;

procedure TFtIconsTest.TestMonochromeDarkModeAdaptation();
var
  svgLight, svgDark: string;
begin
  svgLight := FtGetIconSvg('nav-back', False);
  svgDark  := FtGetIconSvg('nav-back', True);

  AssertTrue('Nav-back light contains #64748b', Pos('#64748b', svgLight) > 0);
  AssertFalse('Nav-back light does not contain #cbd5e1', Pos('#cbd5e1', svgLight) > 0);

  AssertTrue('Nav-back dark contains #cbd5e1', Pos('#cbd5e1', svgDark) > 0);
  AssertFalse('Nav-back dark does not contain #64748b', Pos('#64748b', svgDark) > 0);

  // New folder also adapts
  svgDark := FtGetIconSvg('new-folder', True);
  AssertTrue('New-folder dark contains #cbd5e1', Pos('#cbd5e1', svgDark) > 0);

  // Outline icons also adapt and synthesize -white selected variants
  svgDark := FtGetIconSvg('outline-home', True);
  AssertTrue('Outline-home dark contains #cbd5e1', Pos('#cbd5e1', svgDark) > 0);
  AssertTrue('HasIcon resolves outline-home-white', FtIconManager().HasIcon('outline-home-white'));
  svgDark := FtGetIconSvg('outline-home-white', False);
  AssertTrue('Outline-home-white contains #ffffff', Pos('#ffffff', svgDark) > 0);
  AssertFalse('Outline-home-white does not contain #64748b', Pos('#64748b', svgDark) > 0);

  // Custom monochrome colors
  FtIconManager().SetMonochromeColors('#123456', '#abcdef');
  svgDark := FtGetIconSvg('nav-back', True);
  AssertTrue('Custom dark monochrome color used', Pos('#abcdef', svgDark) > 0);

  // Restore default monochrome colors
  FtIconManager().SetMonochromeColors('#64748b', '#cbd5e1');
end;

procedure TFtIconsTest.TestCustomIconRegistration();
var
  testSvgLight, testSvgDark: string;
begin
  testSvgLight := '<svg viewBox="0 0 16 16"><circle cx="8" cy="8" r="5" fill="#ff0000"/></svg>';
  testSvgDark  := '<svg viewBox="0 0 16 16"><circle cx="8" cy="8" r="5" fill="#00ff00"/></svg>';

  FtRegisterIcon('test-circle-custom', testSvgLight, testSvgDark);
  AssertTrue('Registered icon exists', FtIconManager().HasIcon('test-circle-custom'));
  AssertEquals('Light SVG match', testSvgLight, FtGetIconSvg('test-circle-custom', False));
  AssertEquals('Dark SVG match', testSvgDark, FtGetIconSvg('test-circle-custom', True));
end;

procedure TFtIconsTest.TestIconBitmapRendering();
var
  img: TFloriaImage;
begin
  img := FtGetIconBitmap('folder', 16, 16, False);
  AssertNotNull('Folder bitmap not nil', img);
  AssertEquals('Folder bitmap width 16', 16, img.Width);
  AssertEquals('Folder bitmap height 16', 16, img.Height);
  img.Free();

  img := FtGetIconBitmap('nav-back', 24, 24, True);
  AssertNotNull('Nav-back dark bitmap not nil', img);
  AssertEquals('Nav-back bitmap width 24', 24, img.Width);
  AssertEquals('Nav-back bitmap height 24', 24, img.Height);
  img.Free();

  img := FtGetIconBitmap('new-folder', 32, 32, False);
  AssertNotNull('New-folder bitmap not nil', img);
  AssertEquals('New-folder bitmap width 32', 32, img.Width);
  AssertEquals('New-folder bitmap height 32', 32, img.Height);
  img.Free();

  img := FtGetIconBitmap('outline-home', 16, 16, True);
  AssertNotNull('Outline-home bitmap not nil', img);
  AssertEquals('Outline-home bitmap width 16', 16, img.Width);
  AssertEquals('Outline-home bitmap height 16', 16, img.Height);
  img.Free();

  img := FtGetIconBitmap('wlan', 16, 16, False);
  AssertNotNull('WLAN bitmap not nil', img);
  AssertEquals('WLAN bitmap width 16', 16, img.Width);
  img.Free();

  img := FtGetIconBitmap('wired', 16, 16, False);
  AssertNotNull('Wired bitmap not nil', img);
  img.Free();

  img := FtGetIconBitmap('appearance', 16, 16, False);
  AssertNotNull('Appearance bitmap not nil', img);
  AssertEquals('Appearance bitmap width 16', 16, img.Width);
  AssertEquals('Appearance bitmap height 16', 16, img.Height);
  img.Free();

  img := FtGetIconBitmap('appearance', 16, 16, True);
  AssertNotNull('Appearance dark bitmap not nil', img);
  AssertEquals('Appearance dark bitmap width 16', 16, img.Width);
  img.Free();

  img := FtGetIconBitmap('appearance-white', 16, 16, False);
  AssertNotNull('Appearance white bitmap not nil', img);
  AssertEquals('Appearance white bitmap width 16', 16, img.Width);
  img.Free();

  img := FtGetIconBitmap('dock', 16, 16, False);
  AssertNotNull('Dock bitmap not nil', img);
  img.Free();

  img := FtGetIconBitmap('user', 16, 16, False);
  AssertNotNull('User bitmap not nil', img);
  img.Free();

  img := FtGetIconBitmap('language', 16, 16, False);
  AssertNotNull('Language bitmap not nil', img);
  img.Free();

  img := FtGetIconBitmap('battery', 16, 16, False);
  AssertNotNull('Battery bitmap not nil', img);
  img.Free();

  img := FtGetIconBitmap('lock', 16, 16, False);
  AssertNotNull('Lock bitmap not nil', img);
  img.Free();
end;

procedure TFtIconsTest.TestFileTypeIconsExistAndRender();
const
  ExpectedIcons: array[0..15] of string = (
    'folder',
    'file',
    'file-text',
    'file-pdf',
    'file-document',
    'file-spreadsheet',
    'file-presentation',
    'file-image',
    'file-code',
    'file-archive',
    'file-audio',
    'file-video',
    'file-package',
    'file-executable',
    'file-font',
    'file-disk-image'
  );
var
  i: Integer;
  iconName: string;
  img16, img48: TFloriaImage;
begin
  for i := 0 to High(ExpectedIcons) do
  begin
    iconName := ExpectedIcons[i];
    AssertTrue('Icon manager has ' + iconName, FtIconManager().HasIcon(iconName));
    AssertTrue('SVG for ' + iconName + ' is non-empty', Length(FtGetIconSvg(iconName)) > 0);

    img16 := FtGetIconBitmap(iconName, 16, 16, False);
    try
      AssertNotNull('16px bitmap not nil for ' + iconName, img16);
      AssertEquals('16px width for ' + iconName, 16, img16.Width);
      AssertEquals('16px height for ' + iconName, 16, img16.Height);
    finally
      img16.Free();
    end;

    img48 := FtGetIconBitmap(iconName, 48, 48, False);
    try
      AssertNotNull('48px bitmap not nil for ' + iconName, img48);
      AssertEquals('48px width for ' + iconName, 48, img48.Width);
      AssertEquals('48px height for ' + iconName, 48, img48.Height);
    finally
      img48.Free();
    end;
  end;

  // Test aliases
  AssertTrue('Has text alias', FtIconManager().HasIcon('text'));
  AssertTrue('Has pdf alias', FtIconManager().HasIcon('pdf'));
  AssertTrue('Has document alias', FtIconManager().HasIcon('document'));
  AssertTrue('Has spreadsheet alias', FtIconManager().HasIcon('spreadsheet'));
  AssertTrue('Has presentation alias', FtIconManager().HasIcon('presentation'));
  AssertTrue('Has audio alias', FtIconManager().HasIcon('audio'));
  AssertTrue('Has video alias', FtIconManager().HasIcon('video'));
  AssertTrue('Has package alias', FtIconManager().HasIcon('package'));
  AssertTrue('Has executable alias', FtIconManager().HasIcon('executable'));
  AssertTrue('Has font alias', FtIconManager().HasIcon('font'));
  AssertTrue('Has iso alias', FtIconManager().HasIcon('iso'));
end;

procedure TFtIconsTest.TestStaticResourceVariantsAndEmbedding();
const
  WhiteIcons: array[0..2] of string = ('wlan-white', 'display-white', 'rotate-90-white');
var
  i: Integer;
  svg, svgLight, svgDark: string;
begin
  AssertTrue('RT_RCDATA FT_ICON_WLAN_WHITE embedded',
    System.FindResource(HInstance, 'FT_ICON_WLAN_WHITE', RT_RCDATA) <> 0);
  AssertTrue('RT_RCDATA FT_ICON_DISTRO_LOGO_DARK embedded',
    System.FindResource(HInstance, 'FT_ICON_DISTRO_LOGO_DARK', RT_RCDATA) <> 0);
  AssertTrue('RT_RCDATA FT_ICON_INFO_ACCENT_DARK embedded',
    System.FindResource(HInstance, 'FT_ICON_INFO_ACCENT_DARK', RT_RCDATA) <> 0);

  FtIconManager().SetMonochromeColors('#123456', '#abcdef');
  try
    for i := 0 to High(WhiteIcons) do
    begin
      svg := FtGetIconSvg(WhiteIcons[i], False);
      AssertTrue(WhiteIcons[i] + ' contains #ffffff', Pos('#ffffff', svg) > 0);
      AssertFalse(WhiteIcons[i] + ' excludes #64748b', Pos('#64748b', svg) > 0);
      AssertFalse(WhiteIcons[i] + ' is unaffected by monochrome override',
        Pos('#abcdef', FtGetIconSvg(WhiteIcons[i], True)) > 0);
    end;
  finally
    FtIconManager().SetMonochromeColors('#64748b', '#cbd5e1');
  end;

  svgLight := FtGetIconSvg('info-accent', False);
  svgDark := FtGetIconSvg('info-accent', True);
  AssertTrue('info-accent light/dark variants differ', svgLight <> svgDark);

  svgLight := FtGetIconSvg('distro-logo', False);
  svgDark := FtGetIconSvg('distro-logo', True);
  AssertTrue('distro-logo light/dark variants differ', svgLight <> svgDark);
end;

procedure TFtCssTest.TestColorParsing();
var
  col: TFtRgbaColor;
begin
  AssertTrue('Parse #ff0000', FtParseColor('#ff0000', col));
  AssertEquals('Red R', 1.0, Round(col.R * 100.0) / 100.0);
  AssertEquals('Red G', 0.0, Round(col.G * 100.0) / 100.0);
  AssertEquals('Red B', 0.0, Round(col.B * 100.0) / 100.0);
  AssertEquals('Red A', 1.0, Round(col.A * 100.0) / 100.0);

  AssertTrue('Parse #00ff0080', FtParseColor('#00ff0080', col));
  AssertEquals('Green G', 1.0, Round(col.G * 100.0) / 100.0);
  AssertTrue('Alpha ~ 0.5', Abs(col.A - 0.50) < 0.02);

  AssertTrue('Parse rgb(255, 128, 0)', FtParseColor('rgb(255, 128, 0)', col));
  AssertEquals('RGB R', 1.0, Round(col.R * 100.0) / 100.0);
  AssertTrue('RGB G ~ 0.5', Abs(col.G - (128.0 / 255.0)) < 0.01);

  AssertTrue('Parse transparent', FtParseColor('transparent', col));
  AssertEquals('Transparent A', 0.0, col.A);

  AssertTrue('Parse white', FtParseColor('white', col));
  AssertEquals('White R', 1.0, col.R);
  AssertEquals('White G', 1.0, col.G);
  AssertEquals('White B', 1.0, col.B);
end;

procedure TFtCssTest.TestLengthParsing();
var
  v: Double;
begin
  AssertTrue('Parse 16px', FtParseLength('16px', v));
  AssertEquals('Pixels value', 16.0, v);

  AssertTrue('Parse 12.5px', FtParseLength('12.5px', v));
  AssertEquals('Float pixels', 12.5, v);

  AssertTrue('Parse 24', FtParseLength('24', v));
  AssertEquals('Unitless pixels', 24.0, v);
end;

procedure TFtCssTest.TestOpacityParsing();
var
  v: Double;
begin
  AssertTrue('Parse 0.75', FtParseOpacity('0.75', v));
  AssertEquals('Opacity 0.75', 0.75, Round(v * 100.0) / 100.0);

  AssertTrue('Parse 50%', FtParseOpacity('50%', v));
  AssertEquals('Opacity 50%', 0.5, Round(v * 100.0) / 100.0);

  AssertTrue('Parse 1.5 clamps to 1.0', FtParseOpacity('1.5', v));
  AssertEquals('Clamp max', 1.0, v);

  AssertTrue('Parse -0.2 clamps to 0.0', FtParseOpacity('-0.2', v));
  AssertEquals('Clamp min', 0.0, v);
end;

procedure TFtCssTest.TestTransitionParsing();
var
  prop, timing: string;
  durMs: Integer;
begin
  AssertTrue('Parse all 250ms ease', FtParseTransition('all 250ms ease', prop, durMs, timing));
  AssertEquals('Prop all', 'all', prop);
  AssertEquals('Dur 250ms', 250, durMs);
  AssertEquals('Timing ease', 'ease', timing);

  AssertTrue('Parse background-color 0.3s ease-in-out', FtParseTransition('background-color 0.3s ease-in-out', prop, durMs, timing));
  AssertEquals('Prop bg', 'background-color', prop);
  AssertEquals('Dur 300ms', 300, durMs);
  AssertEquals('Timing ease-in-out', 'ease-in-out', timing);
end;

procedure TFtCssTest.TestStyleSheetResolving();
var
  sheet: TFtStyleSheet;
  css: string;
  st: TFtWidgetStyle;
begin
  sheet := TFtStyleSheet.Create();
  try
    css := 'button {' + LineEnding +
           '    background-color: #1e1e2e;' + LineEnding +
           '    color: #cdd6f4;' + LineEnding +
           '    border-color: #89b4fa;' + LineEnding +
           '    border-width: 1.5px;' + LineEnding +
           '    border-radius: 8px;' + LineEnding +
           '    font-size: 14px;' + LineEnding +
           '    opacity: 0.9;' + LineEnding +
           '}' + LineEnding +
           'button.btn-primary {' + LineEnding +
           '    background-color: #89b4fa;' + LineEnding +
           '    color: #11111b;' + LineEnding +
           '    border-radius: 12px;' + LineEnding +
           '}';

    AssertTrue('Load CSS string', sheet.LoadFromString(css));

    // Resolve unclassed button
    st := sheet.ResolveStyle('button', '', '', '');
    AssertTrue('Has bg', st.HasBgColor);
    AssertTrue('Has border width', st.HasBorderWidth);
    AssertEquals('Border width 1.5', 1.5, st.BorderWidth);
    AssertEquals('Border radius 8.0', 8.0, st.BorderRadius);
    AssertEquals('Font size 14.0', 14.0, st.FontSize);
    AssertTrue('Opacity ~ 0.9', Abs(st.Opacity - 0.9) < 0.01);

    // Resolve button with class .btn-primary
    st := sheet.ResolveStyle('button', '', 'btn-primary', '');
    AssertTrue('Has bg', st.HasBgColor);
    AssertEquals('Class overridden border radius 12.0', 12.0, st.BorderRadius);
    // Preserves inherited or non-overridden properties from base rule
    AssertTrue('Retains border width', st.HasBorderWidth);
    AssertEquals('Retains border width 1.5', 1.5, st.BorderWidth);
  finally
    sheet.Free();
  end;
end;

procedure TFtCssTest.TestPseudoClassResolving();
var
  sheet: TFtStyleSheet;
  css: string;
  stNormal, stHover, stActive, stChecked, stDisabled: TFtWidgetStyle;
begin
  sheet := TFtStyleSheet.Create();
  try
    css := 'button.test-btn {' + LineEnding +
           '    background-color: #3b82f6;' + LineEnding +
           '}' + LineEnding +
           'button.test-btn:hover {' + LineEnding +
           '    background-color: #2563eb;' + LineEnding +
           '}' + LineEnding +
           'button.test-btn:active {' + LineEnding +
           '    background-color: #1d4ed8;' + LineEnding +
           '}' + LineEnding +
           'button.test-btn:checked {' + LineEnding +
           '    background-color: #10b981;' + LineEnding +
           '}' + LineEnding +
           'button.test-btn:disabled {' + LineEnding +
           '    opacity: 0.5;' + LineEnding +
           '}';

    AssertTrue('Load CSS', sheet.LoadFromString(css));

    stNormal   := sheet.ResolveStyle('button', '', 'test-btn', '');
    stHover    := sheet.ResolveStyle('button', '', 'test-btn', ':hover');
    stActive   := sheet.ResolveStyle('button', '', 'test-btn', ':active');
    stChecked  := sheet.ResolveStyle('button', '', 'test-btn', ':checked');
    stDisabled := sheet.ResolveStyle('button', '', 'test-btn', ':disabled');

    AssertTrue('Normal has bg', stNormal.HasBgColor);
    AssertTrue('Hover has bg', stHover.HasBgColor);
    AssertTrue('Active has bg', stActive.HasBgColor);
    AssertTrue('Checked has bg', stChecked.HasBgColor);
    AssertTrue('Disabled has opacity', stDisabled.HasOpacity);

    // Verify hover color differs from normal color
    AssertFalse('Hover != Normal R', (Abs(stHover.BgColor.R - stNormal.BgColor.R) < 0.001) and
                                     (Abs(stHover.BgColor.G - stNormal.BgColor.G) < 0.001) and
                                     (Abs(stHover.BgColor.B - stNormal.BgColor.B) < 0.001));

    // Verify checked color is distinct green (#10b981)
    AssertTrue('Checked green channel high', stChecked.BgColor.G > 0.6);

    // Verify disabled opacity
    AssertEquals('Disabled opacity 0.5', 0.5, Round(stDisabled.Opacity * 100.0) / 100.0);
  finally
    sheet.Free();
  end;
end;

procedure TFtCssTest.TestSpecificityAndInlineStyle();
var
  sheet: TFtStyleSheet;
  css: string;
  st: TFtWidgetStyle;
begin
  sheet := TFtStyleSheet.Create();
  try
    css := 'button { background-color: #111111; border-radius: 4px; }' + LineEnding +
           '.btn { background-color: #222222; }' + LineEnding +
           '#my-btn { background-color: #333333; }';

    AssertTrue('Load CSS', sheet.LoadFromString(css));

    // ID selector wins over class and tag
    st := sheet.ResolveStyle('button', 'my-btn', 'btn', '');
    AssertTrue('Has bg', st.HasBgColor);
    // #333333 -> 0x33 / 255 = 0.2
    AssertTrue('ID selector wins', Abs(st.BgColor.R - (51.0 / 255.0)) < 0.01);
    AssertEquals('Border radius from tag rule', 4.0, st.BorderRadius);

    // Inline CSS overrides stylesheet ID rule
    st := sheet.ResolveStyle('button', 'my-btn', 'btn', '', 'background-color: #ffffff; border-radius: 16px;');
    AssertEquals('Inline bg R = 1.0', 1.0, Round(st.BgColor.R * 100.0) / 100.0);
    AssertEquals('Inline border radius = 16.0', 16.0, st.BorderRadius);

    // Test border: none; in inline CSS correctly clears border
    st := sheet.ResolveStyle('button', '', '', '', 'border: none;');
    AssertTrue('Inline border: none sets HasBorderWidth', st.HasBorderWidth);
    AssertEquals('Inline border: none sets BorderWidth to 0.0', 0.0, st.BorderWidth);
    AssertFalse('Inline border: none clears HasBorderColor', st.HasBorderColor);

    // Test border-style: none; in inline CSS
    st := sheet.ResolveStyle('treeview', '', '', '', 'border-style: none;');
    AssertTrue('Inline border-style: none sets HasBorderWidth', st.HasBorderWidth);
    AssertEquals('Inline border-style: none sets BorderWidth to 0.0', 0.0, st.BorderWidth);
    AssertFalse('Inline border-style: none clears HasBorderColor', st.HasBorderColor);
  finally
    sheet.Free();
  end;
end;

procedure TFtCssTest.TestRootPseudoClassResolving();
var
  sheet: TFtStyleSheet;
  css: string;
  stWindow, stBtnNormal, stBtnHover, stBtnDisabled, stBtnCustom: TFtWidgetStyle;
begin
  sheet := TFtStyleSheet.Create();
  try
    css := ':root {' + LineEnding +
           '    color: #1e293b;' + LineEnding +
           '    background-color: #ffffff;' + LineEnding +
           '    border-color: #cbd5e1;' + LineEnding +
           '}' + LineEnding +
           ':root:hover {' + LineEnding +
           '    color: #2563eb;' + LineEnding +
           '    background-color: #f1f5f9;' + LineEnding +
           '}' + LineEnding +
           ':root:disabled {' + LineEnding +
           '    color: #94a3b8;' + LineEnding +
           '    background-color: #f8fafc;' + LineEnding +
           '}' + LineEnding +
           'button.styled {' + LineEnding +
           '    border-width: 2px;' + LineEnding +
           '}' + LineEnding +
           'button.custom {' + LineEnding +
           '    color: #ef4444;' + LineEnding +
           '    background-color: #fee2e2;' + LineEnding +
           '}';

    AssertTrue('Load CSS with :root', sheet.LoadFromString(css));

    // 1. :root directly styles window
    stWindow := sheet.ResolveStyle('window', '', '', '');
    AssertTrue('Window has bg', stWindow.HasBgColor);
    AssertTrue('Window has text color', stWindow.HasTextColor);
    AssertTrue('Window has border color', stWindow.HasBorderColor);
    AssertEquals('Window bg R is 1.0', 1.0, Round(stWindow.BgColor.R * 100.0) / 100.0);

    // 2. Widget without color automatically inherits :root baseline text color and border color
    stBtnNormal := sheet.ResolveStyle('button', '', 'styled', '');
    AssertTrue('Button normal inherits root text color', stBtnNormal.HasTextColor);
    AssertEquals('Root text R ~ 0.12', 0.12, Round(stBtnNormal.TextColor.R * 100.0) / 100.0);
    AssertTrue('Button normal inherits root border color', stBtnNormal.HasBorderColor);

    // 3. Widget on hover inherits :root:hover baseline
    stBtnHover := sheet.ResolveStyle('button', '', 'styled', ':hover');
    AssertTrue('Button hover inherits hover text color', stBtnHover.HasTextColor);
    AssertTrue('Hover text color is blue', (stBtnHover.TextColor.B > 0.8) and (stBtnHover.TextColor.R < 0.3));
    AssertTrue('Button hover inherits hover bg', stBtnHover.HasBgColor);

    // 4. Widget on disabled inherits :root:disabled baseline
    stBtnDisabled := sheet.ResolveStyle('button', '', 'styled', ':disabled');
    AssertTrue('Button disabled inherits disabled text color', stBtnDisabled.HasTextColor);
    AssertTrue('Button disabled inherits disabled bg', stBtnDisabled.HasBgColor);

    // 5. Widget with explicit override does not get overwritten by baseline
    stBtnCustom := sheet.ResolveStyle('button', '', 'custom', '');
    AssertTrue('Custom has text color', stBtnCustom.HasTextColor);
    AssertTrue('Custom text is red', stBtnCustom.TextColor.R > 0.8);
    AssertTrue('Custom has bg', stBtnCustom.HasBgColor);
  finally
    sheet.Free();
  end;
end;

procedure TFtCssTest.TestCssVariablesAndCustomProperties();
var
  sheet: TFtStyleSheet;
  css: string;
  stLight, stDark, stSpecial, stFallback: TFtWidgetStyle;
begin
  sheet := TFtStyleSheet.Create();
  try
    css := ':root {' + LineEnding +
           '    --bg-main: #ffffff;' + LineEnding +
           '    --text-main: #0f172a;' + LineEnding +
           '    --accent: #3b82f6;' + LineEnding +
           '    --radius: 8px;' + LineEnding +
           '    --border-main: 1.5px solid #e2e8f0;' + LineEnding +
           '}' + LineEnding +
           '.dark {' + LineEnding +
           '    --bg-main: #0f172a;' + LineEnding +
           '    --text-main: #f8fafc;' + LineEnding +
           '    --accent: #60a5fa;' + LineEnding +
           '}' + LineEnding +
           'button.themed {' + LineEnding +
           '    background-color: var(--bg-main);' + LineEnding +
           '    color: var(--text-main);' + LineEnding +
           '    border-radius: var(--radius);' + LineEnding +
           '    border: var(--border-main);' + LineEnding +
           '}' + LineEnding +
           'button.special {' + LineEnding +
           '    --bg-main: #10b981;' + LineEnding +
           '    background-color: var(--bg-main);' + LineEnding +
           '}' + LineEnding +
           'button.fallback {' + LineEnding +
           '    background-color: var(--undefined-bg, #a855f7);' + LineEnding +
           '    color: var(--undefined-text, var(--accent, #000000));' + LineEnding +
           '}';

    AssertTrue('Load CSS with custom properties', sheet.LoadFromString(css));

    // 1. Light mode resolution
    stLight := sheet.ResolveStyle('button', '', 'themed', '');
    AssertTrue('Light button has bg', stLight.HasBgColor);
    AssertEquals('Light bg is #ffffff', 1.0, Round(stLight.BgColor.R * 100.0) / 100.0);
    AssertTrue('Light button has text', stLight.HasTextColor);
    AssertTrue('Light button has border width 1.5', Abs(stLight.BorderWidth - 1.5) < 0.01);
    AssertEquals('Light button has radius 8.0', 8.0, stLight.BorderRadius);

    // 2. Dark mode resolution overrides variables
    stDark := sheet.ResolveStyle('button', '', 'themed dark', '');
    AssertTrue('Dark button has bg', stDark.HasBgColor);
    AssertTrue('Dark bg is dark (#0f172a)', stDark.BgColor.R < 0.1);
    AssertTrue('Dark text is white (#f8fafc)', stDark.TextColor.R > 0.9);
    // Preserves non-overridden variable --radius
    AssertEquals('Dark button retains radius 8.0', 8.0, stDark.BorderRadius);

    // 3. Local element override takes precedence over :root
    stSpecial := sheet.ResolveStyle('button', '', 'special', '');
    AssertTrue('Special button has green bg (#10b981)', stSpecial.BgColor.G > 0.7);

    // 4. Fallback support with nested var()
    stFallback := sheet.ResolveStyle('button', '', 'fallback', '');
    AssertTrue('Fallback bg resolved to #a855f7', (stFallback.BgColor.R > 0.6) and (stFallback.BgColor.B > 0.9));
    AssertTrue('Nested fallback resolved to --accent (#3b82f6)', stFallback.TextColor.B > 0.9);

    // 5. Public helper methods
    AssertEquals('Query variable --accent', '#3b82f6', sheet.GetVariable('--accent'));
    AssertEquals('Query variable in dark mode', '#60a5fa', sheet.GetVariable('--accent', 'dark'));
    AssertTrue('ResolveString replaces vars', Pos('#3b82f6', sheet.ResolveString('2px solid var(--accent)')) > 0);
  finally
    sheet.Free();
  end;
end;

procedure TFtCssTest.TestDefaultThemeWithRootVariables();
var
  sheet: TFtStyleSheet;
  stBtnLight, stBtnDark, stBtnHoverDark, stEntryLight, stEntryDark, stWinLight, stWinDark: TFtWidgetStyle;
  stLabelLight, stLabelDark, stMenuDisLight, stMenuDisDark: TFtWidgetStyle;
  disCol: TFtRgbColor;
  path: string;
begin
  sheet := TFtStyleSheet.Create();
  try
    path := 'themes/default.css';
    if not FileExists(path) then path := '../themes/default.css';
    AssertTrue('themes/default.css exists', FileExists(path));
    AssertTrue('Load default.css', sheet.LoadFromFile(path));

    // 1. Light mode button
    stBtnLight := sheet.ResolveStyle('button', '', '', '');
    AssertTrue('Light button has bg', stBtnLight.HasBgColor);
    AssertTrue('Light button bg ~ #f5f7fa', Abs(stBtnLight.BgColor.R - (245.0 / 255.0)) < 0.02);
    AssertTrue('Light button has text #334155', Abs(stBtnLight.TextColor.R - (51.0 / 255.0)) < 0.02);
    AssertTrue('Light button has border #ccd1d9', Abs(stBtnLight.BorderColor.R - (204.0 / 255.0)) < 0.02);

    // 2. Dark mode button (variables automatically switch via .dark)
    stBtnDark := sheet.ResolveStyle('button', '', 'dark', '');
    AssertTrue('Dark button has bg', stBtnDark.HasBgColor);
    AssertTrue('Dark button bg ~ #25282e', Abs(stBtnDark.BgColor.R - (37.0 / 255.0)) < 0.02);
    AssertTrue('Dark button text ~ #d9dee6', Abs(stBtnDark.TextColor.R - (217.0 / 255.0)) < 0.02);
    AssertTrue('Dark button border ~ #3b4048', Abs(stBtnDark.BorderColor.R - (59.0 / 255.0)) < 0.02);

    // 3. Dark mode button hover
    stBtnHoverDark := sheet.ResolveStyle('button', '', 'dark', ':hover');
    AssertTrue('Dark button hover bg ~ #2d323b', Abs(stBtnHoverDark.BgColor.R - (45.0 / 255.0)) < 0.02);
    AssertTrue('Dark button hover text #ffffff', Abs(stBtnHoverDark.TextColor.R - 1.0) < 0.02);
    AssertTrue('Dark button hover border #60a5fa', Abs(stBtnHoverDark.BorderColor.R - (96.0 / 255.0)) < 0.02);

    // 4. Entry surface
    stEntryLight := sheet.ResolveStyle('textinput', '', '', '');
    AssertTrue('Entry light bg is white', Abs(stEntryLight.BgColor.R - 1.0) < 0.01);

    stEntryDark := sheet.ResolveStyle('textinput', '', 'dark', '');
    AssertTrue('Entry dark bg ~ #27272a', Abs(stEntryDark.BgColor.R - (39.0 / 255.0)) < 0.02);

    // 5. Window background and text
    stWinLight := sheet.ResolveStyle('window', '', '', '');
    AssertTrue('Window light bg ~ #f0f2f5', Abs(stWinLight.BgColor.R - (240.0 / 255.0)) < 0.02);

    stWinDark := sheet.ResolveStyle('window', '', 'dark', '');
    AssertTrue('Window dark bg ~ #18181b', Abs(stWinDark.BgColor.R - (24.0 / 255.0)) < 0.02);

    // 6. Label (TFtLabel) must NOT have border in light or dark mode
    stLabelLight := sheet.ResolveStyle('label', '', '', '');
    AssertFalse('Label light has no border color', stLabelLight.HasBorderColor);
    AssertFalse('Label light has no border width', stLabelLight.HasBorderWidth);
    AssertTrue('Label light has text color', stLabelLight.HasTextColor);
    AssertTrue('Label light text ~ #1e293b', Abs(stLabelLight.TextColor.R - (30.0 / 255.0)) < 0.03);

    stLabelDark := sheet.ResolveStyle('label', '', 'dark', '');
    AssertFalse('Label dark has no border color', stLabelDark.HasBorderColor);
    AssertFalse('Label dark has no border width', stLabelDark.HasBorderWidth);
    AssertTrue('Label dark has text color', stLabelDark.HasTextColor);
    AssertTrue('Label dark text ~ #f1f5f9', Abs(stLabelDark.TextColor.R - (241.0 / 255.0)) < 0.03);

    // 7. Menu disabled text color
    stMenuDisLight := sheet.ResolveStyle('menu', '', '', ':disabled');
    AssertTrue('Menu disabled light has text color', stMenuDisLight.HasTextColor);
    AssertTrue('Menu disabled light is slate-400 (#94a3b8)', Abs(stMenuDisLight.TextColor.R - (148.0 / 255.0)) < 0.03);

    stMenuDisDark := sheet.ResolveStyle('menu', '', 'dark', ':disabled');
    AssertTrue('Menu disabled dark has text color', stMenuDisDark.HasTextColor);
    AssertTrue('Menu disabled dark is zinc-500 (#71717a)', Abs(stMenuDisDark.TextColor.R - (113.0 / 255.0)) < 0.03);

    // 8. Theme manager menu disabled text color
    FtSetDarkMode(False);
    disCol := FtGetTheme().GetMenuDisabledTextColor();
    AssertTrue('Theme light disabled menu text ~ #94a3b8', Abs(disCol.R - (148.0 / 255.0)) < 0.03);

    FtSetDarkMode(True);
    disCol := FtGetTheme().GetMenuDisabledTextColor();
    AssertTrue('Theme dark disabled menu text ~ #71717a', Abs(disCol.R - (113.0 / 255.0)) < 0.03);
    FtSetDarkMode(False);
  finally
    sheet.Free();
  end;
end;

procedure TFtCssTest.TestAmamizuLiquidGlassTheme();
var
  sheet: TFtStyleSheet;
  stBtnLight, stBtnHoverLight, stBtnDark: TFtWidgetStyle;
  stContLight, stContDark, stSwLight, stUrlLight, stWinLight, stWinDark: TFtWidgetStyle;
  path: string;
  accent: TFtRgbColor;
begin
  sheet := TFtStyleSheet.Create();
  try
    path := 'themes/amamizu.css';
    if not FileExists(path) then path := '../themes/amamizu.css';
    AssertTrue('themes/amamizu.css exists', FileExists(path));
    AssertTrue('Load amamizu.css', sheet.LoadFromFile(path));

    // 1. Light Mode Liquid Glass Button
    stBtnLight := sheet.ResolveStyle('button', '', '', '');
    AssertTrue('Light button has translucent bg', stBtnLight.HasBgColor);
    AssertTrue('Light button bg has alpha ~0.70', Abs(stBtnLight.BgColor.A - 0.70) < 0.05);
    AssertTrue('Light button has specular border', stBtnLight.HasBorderColor);
    AssertTrue('Light button border has alpha ~0.90', Abs(stBtnLight.BorderColor.A - 0.90) < 0.05);
    AssertTrue('Light button has radius 9.0', Abs(stBtnLight.BorderRadius - 9.0) < 0.01);
    AssertTrue('Light button has backdrop blur 16px', stBtnLight.HasBackdropBlur and (Abs(stBtnLight.BackdropBlur - 16.0) < 0.01));
    AssertTrue('Light button has shadow', stBtnLight.HasShadow and stBtnLight.EnableShadow);

    // 2. Light Mode Button Hover (water ripple glow)
    stBtnHoverLight := sheet.ResolveStyle('button', '', '', ':hover');
    AssertTrue('Hover button has bg alpha ~0.92', Abs(stBtnHoverLight.BgColor.A - 0.92) < 0.05);
    AssertTrue('Hover button has aqua glow border', (stBtnHoverLight.BorderColor.B > 0.8) and (stBtnHoverLight.BorderColor.G > 0.5));

    // 3. Dark Mode Liquid Glass Button (Midnight Rain)
    stBtnDark := sheet.ResolveStyle('button', '', 'dark', '');
    AssertTrue('Dark button has dark translucent bg alpha ~0.65', Abs(stBtnDark.BgColor.A - 0.65) < 0.05);
    AssertTrue('Dark button text is white', stBtnDark.TextColor.R > 0.9);

    // 4. Frosted Glass Panel / Card
    stContLight := sheet.ResolveStyle('panel', '', '', '');
    AssertTrue('Panel has translucent bg alpha ~0.65', Abs(stContLight.BgColor.A - 0.65) < 0.05);
    AssertTrue('Panel has backdrop blur 20px', stContLight.HasBackdropBlur and (Abs(stContLight.BackdropBlur - 20.0) < 0.01));
    AssertTrue('Panel has radius 12.0', Abs(stContLight.BorderRadius - 12.0) < 0.01);

    stContDark := sheet.ResolveStyle('panel', '', 'dark', '');
    AssertTrue('Dark panel has backdrop blur 20px', stContDark.HasBackdropBlur and (Abs(stContDark.BackdropBlur - 20.0) < 0.01));
    AssertTrue('Dark panel has translucent bg alpha ~0.65', Abs(stContDark.BgColor.A - 0.65) < 0.05);

    // 5. Capsules: Switch & UrlEntry
    stSwLight := sheet.ResolveStyle('switch', '', '', '');
    AssertTrue('Switch has capsule radius', stSwLight.HasBorderRadius and (stSwLight.BorderRadius >= 9999.0));

    stUrlLight := sheet.ResolveStyle('urlbar', '', '', '');
    AssertTrue('UrlEntry has capsule radius', stUrlLight.HasBorderRadius and (stUrlLight.BorderRadius >= 9999.0));

    // 6. Window background (Morning Rain vs Midnight Rain)
    stWinLight := sheet.ResolveStyle('window', '', '', '');
    AssertTrue('Light window bg ~ #eaf2f8', (stWinLight.BgColor.R > 0.85) and (stWinLight.BgColor.B > 0.90));

    stWinDark := sheet.ResolveStyle('window', '', 'dark', '');
    AssertTrue('Dark window bg ~ #0b111e', (stWinDark.BgColor.R < 0.10) and (stWinDark.BgColor.B < 0.15));

    // 7. Dynamic theme switching via FtThemeManager
    AssertTrue('FtThemeManager set amamizu theme', FtThemeManager().SetTheme('amamizu'));
    AssertEquals('Active theme name is amamizu', 'amamizu', FtThemeManager().GetThemeName());

    accent := FtGetTheme().GetAccentColor();
    AssertTrue('Amamizu accent color blue channel is prominent', accent.B > 0.7);

    // Revert back to default theme
    FtThemeManager().SetTheme('default');
  finally
    sheet.Free();
  end;
end;

{ TFtSvgTest }

procedure TFtSvgTest.TestSVGRasterizeRect();
var
  svg: string;
  bmp: TFloriaImage;
  p: PByte;
begin
  svg := '<svg width="100" height="100" viewBox="0 0 100 100">' +
         '  <rect x="10" y="10" width="80" height="80" fill="#ff0000" />' +
         '</svg>';
  bmp := TFtSVGRenderer.RenderStringToBitmap(svg, 100, 100);
  try
    AssertEquals('Width', 100, bmp.Width);
    AssertEquals('Height', 100, bmp.Height);

    // Center pixel (50, 50) must be red (BGRA: B=0, G=0, R=255, A=255)
    p := PByte(bmp.PixelBuffer) + (50 * bmp.Stride + 50 * 4);
    AssertTrue('Center pixel Red >= 240', p[2] >= 240);
    AssertTrue('Center pixel Green <= 10', p[1] <= 10);
    AssertTrue('Center pixel Blue <= 10', p[0] <= 10);
    AssertTrue('Center pixel Alpha >= 240', p[3] >= 240);

    // Outside pixel (2, 2) must be transparent
    p := PByte(bmp.PixelBuffer) + (2 * bmp.Stride + 2 * 4);
    AssertEquals('Outside pixel Alpha', 0, p[3]);
  finally
    bmp.Free();
  end;
end;

procedure TFtSvgTest.TestSVGRasterizeCircle();
var
  svg: string;
  bmp: TFloriaImage;
  p: PByte;
begin
  svg := '<svg width="100" height="100" viewBox="0 0 100 100">' +
         '  <circle cx="50" cy="50" r="30" fill="#00ff00" />' +
         '</svg>';
  bmp := TFtSVGRenderer.RenderStringToBitmap(svg, 100, 100);
  try
    // Center pixel (50, 50) must be green
    p := PByte(bmp.PixelBuffer) + (50 * bmp.Stride + 50 * 4);
    AssertTrue('Center pixel Green >= 240', p[1] >= 240);
    AssertTrue('Center pixel Red <= 10', p[2] <= 10);
    AssertTrue('Center pixel Alpha >= 240', p[3] >= 240);

    // Outside pixel (5, 5) must be transparent
    p := PByte(bmp.PixelBuffer) + (5 * bmp.Stride + 5 * 4);
    AssertEquals('Outside pixel Alpha', 0, p[3]);
  finally
    bmp.Free();
  end;
end;

procedure TFtSvgTest.TestSVGRasterizePath();
var
  svg: string;
  bmp: TFloriaImage;
  p: PByte;
begin
  svg := '<svg width="100" height="100" viewBox="0 0 100 100">' +
         '  <path d="M 20 20 L 80 20 L 80 80 L 20 80 Z" fill="#0000ff" />' +
         '</svg>';
  bmp := TFtSVGRenderer.RenderStringToBitmap(svg, 100, 100);
  try
    // Center pixel (50, 50) must be blue
    p := PByte(bmp.PixelBuffer) + (50 * bmp.Stride + 50 * 4);
    AssertTrue('Center pixel Blue >= 240', p[0] >= 240);
    AssertTrue('Center pixel Red <= 10', p[2] <= 10);
    AssertTrue('Center pixel Alpha >= 240', p[3] >= 240);
  finally
    bmp.Free();
  end;
end;

procedure TFtSvgTest.TestSVGRasterizeUseAndGroup();
var
  svg: string;
  bmp: TFloriaImage;
  p: PByte;
begin
  svg := '<svg width="100" height="100">' +
         '  <defs>' +
         '    <rect id="box" width="40" height="40" fill="#ffff00" />' +
         '  </defs>' +
         '  <g transform="translate(30, 30)">' +
         '    <use href="#box" />' +
         '  </g>' +
         '</svg>';
  bmp := TFtSVGRenderer.RenderStringToBitmap(svg, 100, 100);
  try
    // Pixel inside the used box (50, 50) must be yellow (R=255, G=255, B=0)
    p := PByte(bmp.PixelBuffer) + (50 * bmp.Stride + 50 * 4);
    AssertTrue('Used box Red >= 240', p[2] >= 240);
    AssertTrue('Used box Green >= 240', p[1] >= 240);
    AssertTrue('Used box Blue <= 10', p[0] <= 10);
    AssertTrue('Used box Alpha >= 240', p[3] >= 240);

    // Pixel outside (10, 10) must be transparent
    p := PByte(bmp.PixelBuffer) + (10 * bmp.Stride + 10 * 4);
    AssertEquals('Outside Alpha', 0, p[3]);
  finally
    bmp.Free();
  end;
end;

procedure TFtSvgTest.TestBitmapCreateFromSVG();
var
  svg: string;
  bmp: TFloriaImage;
  p: PByte;
begin
  svg := '<svg width="60" height="60" viewBox="0 0 60 60">' +
         '  <rect width="60" height="60" fill="#00ffff" />' +
         '</svg>';
  bmp := TFloriaSVGRenderer.RenderStringToImage(svg, 60, 60);
  try
    AssertEquals('Bmp Width', 60, bmp.Width);
    AssertEquals('Bmp Height', 60, bmp.Height);
    p := PByte(bmp.PixelBuffer) + (30 * bmp.Stride + 30 * 4);
    // Cyan: B=255, G=255, R=0, A=255
    AssertTrue('Cyan Blue >= 240', p[0] >= 240);
    AssertTrue('Cyan Green >= 240', p[1] >= 240);
    AssertTrue('Cyan Red <= 10', p[2] <= 10);
  finally
    bmp.Free();
  end;
end;

procedure TFtSvgTest.TestImageWidgetLoadSVG();
var
  img: TFtImage;
  svg: string;
begin
  img := TFtImage.Create(nil, 0, 0, 100, 100);
  try
    svg := '<svg width="50" height="50"><circle cx="25" cy="25" r="20" fill="#800080" /></svg>';
    img.LoadSVGFromString(svg);
    AssertTrue('SVGDocument assigned', Assigned(img.SVGDocument));
    AssertEquals('Intrinsic Width', 50.0, img.SVGDocument.GetIntrinsicWidth());
  finally
    img.Free();
  end;
end;

procedure TFtSvgTest.TestImageWidgetLoadPNG();
var
  img: TFtImage;
  assetPath: string;
begin
  img := TFtImage.Create(nil, 0, 0, 100, 100);
  try
    if FileExists('examples/assets/emoji_smile.png') then
      assetPath := 'examples/assets/emoji_smile.png'
    else if FileExists('../examples/assets/emoji_smile.png') then
      assetPath := '../examples/assets/emoji_smile.png'
    else
      assetPath := ExtractFilePath(ParamStr(0)) + '../examples/assets/emoji_smile.png';
    AssertTrue('Asset file exists: ' + assetPath, FileExists(assetPath));
    img.LoadFromFile(assetPath);
    AssertTrue('Bitmap assigned', Assigned(img.Bitmap));
    AssertEquals('Width 128', 128, img.Bitmap.Width);
    AssertEquals('Height 128', 128, img.Bitmap.Height);
  finally
    img.Free();
  end;
end;

procedure TFtSvgTest.TestImageWidgetLoadWebP();
var
  img: TFtImage;
  assetPath: string;
begin
  img := TFtImage.Create(nil, 0, 0, 100, 100);
  try
    assetPath := '/home/afumi/Documents/projects/kirana/configsama/scratch/cfsettings.webp';
    if not FileExists(assetPath) then Exit;

    img.LoadFromFile(assetPath);
    AssertTrue('Bitmap assigned', Assigned(img.Bitmap));
    AssertEquals('Width 1200', 1200, img.Bitmap.Width);
    AssertEquals('Height 675', 675, img.Bitmap.Height);
  finally
    img.Free();
  end;
end;

const
  TEST_ANIM_GIF: array[0..422] of Byte = (
    $47, $49, $46, $38, $39, $61, $20, $00, $20, $00, $81, $00, $00, $FF, $FF, $FF,
    $FF, $00, $00, $00, $00, $00, $00, $00, $00, $21, $FF, $0B, $4E, $45, $54, $53,
    $43, $41, $50, $45, $32, $2E, $30, $03, $01, $00, $00, $00, $21, $F9, $04, $00,
    $0A, $00, $00, $00, $2C, $00, $00, $00, $00, $20, $00, $20, $00, $00, $08, $61,
    $00, $03, $08, $1C, $48, $B0, $A0, $40, $00, $08, $13, $2A, $5C, $68, $B0, $21,
    $C1, $85, $10, $15, $3A, $9C, $18, $B1, $E2, $44, $87, $15, $23, $5E, $6C, $98,
    $11, $E2, $46, $83, $1D, $19, $7E, $7C, $18, $32, $E1, $48, $92, $25, $01, $9C,
    $1C, $98, $12, $E1, $CA, $83, $2D, $5F, $06, $68, $A9, $F2, $25, $4D, $99, $37,
    $6D, $C6, $D4, $99, $12, $E7, $CE, $95, $34, $83, $0A, $1D, $4A, $B4, $A8, $D1,
    $A3, $48, $93, $2A, $5D, $CA, $B4, $A9, $D3, $A7, $50, $A3, $4A, $9D, $BA, $30,
    $20, $00, $21, $F9, $04, $01, $0F, $00, $02, $00, $2C, $00, $00, $00, $00, $19,
    $00, $19, $00, $81, $FF, $FF, $FF, $00, $FF, $00, $00, $00, $00, $00, $00, $00,
    $08, $62, $00, $01, $08, $1C, $48, $B0, $A0, $40, $01, $08, $13, $22, $34, $C8,
    $90, $A0, $42, $85, $0D, $23, $3E, $4C, $18, $B1, $E1, $C4, $85, $15, $0D, $5E,
    $14, $90, $51, $E3, $C5, $8E, $05, $37, $82, $74, $F8, $91, $61, $80, $93, $28,
    $53, $AA, $3C, $D9, $70, $A5, $CB, $94, $2D, $5F, $BE, $8C, $29, $73, $25, $CD,
    $9A, $30, $4D, $E2, $54, $79, $73, $67, $80, $9E, $3B, $81, $E2, $DC, $E8, $33,
    $25, $D1, $A2, $27, $8F, $22, $55, $5A, $94, $A9, $4F, $A7, $3B, $A1, $0E, $BD,
    $88, $F4, $64, $40, $00, $21, $F9, $04, $01, $14, $00, $02, $00, $2C, $08, $00,
    $08, $00, $18, $00, $18, $00, $81, $FF, $FF, $FF, $00, $00, $FF, $00, $00, $00,
    $00, $00, $00, $08, $60, $00, $01, $08, $1C, $48, $B0, $A0, $40, $01, $08, $13,
    $0A, $30, $C8, $90, $A0, $C2, $84, $0D, $23, $3E, $44, $18, $B1, $E1, $C4, $85,
    $15, $0D, $5E, $CC, $A8, $71, $22, $C7, $82, $1B, $3F, $0E, $0C, $69, $30, $80,
    $C9, $93, $28, $53, $06, $68, $A8, $B2, $E5, $49, $96, $2E, $5B, $C2, $8C, $99,
    $72, $26, $CD, $97, $0C, $6F, $D6, $CC, $A9, $13, $67, $C9, $9E, $26, $6D, $EA,
    $BC, $28, $00, $A8, $49, $A2, $46, $03, $20, $35, $BA, $14, $68, $D3, $9E, $4F,
    $87, $5E, $4C, $1A, $10, $00, $3B
  );

  TEST_ANIM_PNG: array[0..359] of Byte = (
    $89, $50, $4E, $47, $0D, $0A, $1A, $0A, $00, $00, $00, $0D, $49, $48, $44, $52,
    $00, $00, $00, $20, $00, $00, $00, $20, $08, $06, $00, $00, $00, $73, $7A, $7A,
    $F4, $00, $00, $00, $08, $61, $63, $54, $4C, $00, $00, $00, $03, $00, $00, $00,
    $00, $CE, $ED, $BA, $C0, $00, $00, $00, $1A, $66, $63, $54, $4C, $00, $00, $00,
    $00, $00, $00, $00, $20, $00, $00, $00, $20, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $01, $00, $0A, $00, $00, $9A, $27, $23, $EA, $00, $00, $00, $35, $49,
    $44, $41, $54, $78, $9C, $ED, $CE, $B1, $11, $00, $20, $0C, $03, $31, $87, $A9,
    $D8, $BF, $62, $2B, $D8, $81, $14, $69, $A4, $DE, $E7, $AF, $9B, $9C, $34, $55,
    $B2, $7F, $B7, $AB, $7B, $DE, $25, $40, $80, $00, $01, $02, $04, $08, $18, $0F,
    $00, $00, $C6, $3D, $C8, $FB, $02, $22, $8F, $83, $A3, $C5, $00, $00, $00, $1A,
    $66, $63, $54, $4C, $00, $00, $00, $01, $00, $00, $00, $19, $00, $00, $00, $19,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $03, $00, $14, $00, $00, $3C, $7C,
    $72, $59, $00, $00, $00, $30, $66, $64, $41, $54, $00, $00, $00, $02, $78, $9C,
    $ED, $CD, $31, $11, $00, $00, $08, $C3, $C0, $80, $7F, $61, $B8, $02, $09, $0C,
    $5D, $93, $B9, $D7, $07, $33, $FB, $AA, $77, $B1, $4C, $8A, $74, $7A, $20, $22,
    $22, $22, $22, $22, $02, $1C, $2A, $4B, $01, $E9, $8E, $EE, $66, $76, $00, $00,
    $00, $1A, $66, $63, $54, $4C, $00, $00, $00, $03, $00, $00, $00, $18, $00, $00,
    $00, $18, $00, $00, $00, $08, $00, $00, $00, $08, $00, $01, $00, $05, $00, $00,
    $51, $FB, $CF, $05, $00, $00, $00, $2C, $66, $64, $41, $54, $00, $00, $00, $04,
    $78, $9C, $63, $60, $18, $05, $A3, $60, $14, $30, $12, $56, $F2, $FF, $04, $25,
    $16, $30, $51, $A2, $79, $D4, $82, $51, $0B, $46, $2D, $18, $B5, $60, $D4, $02,
    $7A, $59, $00, $00, $F2, $21, $01, $E7, $97, $54, $63, $55, $00, $00, $00, $00,
    $49, $45, $4E, $44, $AE, $42, $60, $82
  );

procedure TFtSvgTest.TestImageWidgetLoadAnimatedGIF();
var
  img: TFtImage;
begin
  img := TFtImage.Create(nil, 0, 0, 100, 100);
  try
    img.LoadFromMemory(@TEST_ANIM_GIF[0], Length(TEST_ANIM_GIF));
    AssertTrue('AnimatedImage assigned', Assigned(img.AnimatedImage));
    AssertEquals('Frame count is 3', 3, img.FrameCount);
    AssertTrue('IsPlaying is true by default', img.IsPlaying);
    AssertNotNull('Bitmap returns composited frame', img.Bitmap);
    AssertEquals('Bitmap Width 32', 32, img.Bitmap.Width);
    AssertEquals('Bitmap Height 32', 32, img.Bitmap.Height);
  finally
    img.Free();
  end;
end;

procedure TFtSvgTest.TestImageWidgetLoadAnimatedPNG();
var
  img: TFtImage;
begin
  img := TFtImage.Create(nil, 0, 0, 100, 100);
  try
    img.LoadFromMemory(@TEST_ANIM_PNG[0], Length(TEST_ANIM_PNG));
    AssertTrue('AnimatedImage assigned for APNG', Assigned(img.AnimatedImage));
    AssertEquals('APNG Frame count is 3', 3, img.FrameCount);
    AssertTrue('APNG IsPlaying is true', img.IsPlaying);
    AssertNotNull('APNG Bitmap returns composited frame', img.Bitmap);
    AssertEquals('APNG Bitmap Width 32', 32, img.Bitmap.Width);
    AssertEquals('APNG Bitmap Height 32', 32, img.Bitmap.Height);
  finally
    img.Free();
  end;
end;

procedure TFtSvgTest.TestImageWidgetLoadAnimatedSVG();
var
  img: TFtImage;
  SvgStr: string;
begin
  img := TFtImage.Create(nil, 0, 0, 100, 100);
  try
    SvgStr := '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100">' +
              '  <circle cx="50" cy="50" r="20" fill="blue">' +
              '    <animate attributeName="r" from="20" to="40" dur="2s" repeatCount="indefinite"/>' +
              '  </circle>' +
              '</svg>';
    img.AutoPlay := True;
    img.LoadSVGFromString(SvgStr);

    AssertNotNull('SVG document loaded', img.SVGDocument);
    AssertTrue('SVG has animation', img.SVGDocument.HasAnimation());
    AssertTrue('Autoplay starts animation', img.IsPlaying);

    img.Pause();
    AssertFalse('Paused', img.IsPlaying);

    img.Play();
    AssertTrue('Playing again', img.IsPlaying);

    img.Stop();
    AssertFalse('Stopped', img.IsPlaying);
  finally
    img.Free();
  end;
end;

procedure TFtSvgTest.TestImageWidgetAnimationPlaybackControls();
var
  img: TFtImage;
begin
  img := TFtImage.Create(nil, 0, 0, 100, 100);
  try
    img.LoadFromMemory(@TEST_ANIM_GIF[0], Length(TEST_ANIM_GIF));
    AssertTrue('Initially playing', img.IsPlaying);

    img.Pause();
    AssertFalse('Paused', img.IsPlaying);

    img.Play();
    AssertTrue('Resumed playing', img.IsPlaying);

    img.Stop();
    AssertFalse('Stopped', img.IsPlaying);
    AssertEquals('Frame reset to 0', 0, img.CurrentFrame);

    img.CurrentFrame := 2;
    AssertEquals('Explicit frame set', 2, img.CurrentFrame);
  finally
    img.Free();
  end;
end;

procedure TFtSvgTest.TestImageWidgetDrawAnimation();
var
  img: TFtImage;
  surface: TFloriaImage;
  canvas: TFtCanvasCPU;
begin
  img := TFtImage.Create(nil, 10, 10, 80, 80);
  surface := TFloriaImage.Create(100, 100, fpfBGRA32);
  try
    surface.Clear(255, 255, 255, 255);
    canvas := TFtCanvasCPU.Create(surface);
    try
      img.LoadFromMemory(@TEST_ANIM_GIF[0], Length(TEST_ANIM_GIF));

      img.ScaleMode := ftismFit;
      img.Draw(canvas);

      img.ScaleMode := ftismStretch;
      img.Draw(canvas);

      img.ScaleMode := ftismCenter;
      img.Draw(canvas);

      img.ScaleMode := ftismNone;
      img.Draw(canvas);
    finally
      canvas.Free();
    end;
  finally
    surface.Free();
    img.Free();
  end;
end;

procedure TFtSvgTest.TestSVGRasterizeLinearGradient();
var
  svg: string;
  bmp: TFloriaImage;
  pLeft, pRight: PByte;
begin
  svg := '<svg width="100" height="100">' +
         '  <defs>' +
         '    <linearGradient id="lg1" x1="0%" y1="0%" x2="100%" y2="0%">' +
         '      <stop offset="0%" stop-color="#ff0000" />' +
         '      <stop offset="100%" stop-color="#0000ff" />' +
         '    </linearGradient>' +
         '  </defs>' +
         '  <rect width="100" height="100" fill="url(#lg1)" />' +
         '</svg>';

  bmp := TFtSVGRenderer.RenderStringToBitmap(svg, 100, 100);
  try
    AssertNotNull('Bitmap rendered', bmp);
    // Near left (10, 50): Red dominant (BGRA: p[0]=B, p[1]=G, p[2]=R, p[3]=A)
    pLeft := PByte(bmp.PixelBuffer) + (50 * bmp.Stride + 10 * 4);
    AssertTrue('Left pixel Red >= 200', pLeft[2] >= 200);
    AssertTrue('Left pixel Blue <= 60', pLeft[0] <= 60);
    AssertTrue('Left pixel Alpha >= 240', pLeft[3] >= 240);

    // Near right (90, 50): Blue dominant
    pRight := PByte(bmp.PixelBuffer) + (50 * bmp.Stride + 90 * 4);
    AssertTrue('Right pixel Blue >= 200', pRight[0] >= 200);
    AssertTrue('Right pixel Red <= 60', pRight[2] <= 60);
    AssertTrue('Right pixel Alpha >= 240', pRight[3] >= 240);
  finally
    bmp.Free();
  end;
end;

procedure TFtSvgTest.TestSVGRasterizeRadialGradient();
var
  svg: string;
  bmp: TFloriaImage;
  pCenter, pEdge: PByte;
begin
  svg := '<svg width="100" height="100">' +
         '  <defs>' +
         '    <radialGradient id="rg1" cx="50%" cy="50%" r="50%">' +
         '      <stop offset="0%" stop-color="#ffff00" />' +
         '      <stop offset="100%" stop-color="#000000" />' +
         '    </radialGradient>' +
         '  </defs>' +
         '  <rect width="100" height="100" fill="url(#rg1)" />' +
         '</svg>';

  bmp := TFtSVGRenderer.RenderStringToBitmap(svg, 100, 100);
  try
    AssertNotNull('Bitmap rendered', bmp);
    // Center (50, 50): Yellow (R=255, G=255, B=0, A=255)
    pCenter := PByte(bmp.PixelBuffer) + (50 * bmp.Stride + 50 * 4);
    AssertTrue('Center Red >= 240', pCenter[2] >= 240);
    AssertTrue('Center Green >= 240', pCenter[1] >= 240);
    AssertTrue('Center Blue <= 20', pCenter[0] <= 20);
    AssertTrue('Center Alpha >= 240', pCenter[3] >= 240);

    // Near edge (95, 50): Black (R <= 60, G <= 60, B <= 60)
    pEdge := PByte(bmp.PixelBuffer) + (50 * bmp.Stride + 95 * 4);
    AssertTrue('Edge Red <= 60', pEdge[2] <= 60);
    AssertTrue('Edge Green <= 60', pEdge[1] <= 60);
    AssertTrue('Edge Blue <= 60', pEdge[0] <= 60);
  finally
    bmp.Free();
  end;
end;

{ TFtDesktopWidgetsTest }

procedure TFtDesktopWidgetsTest.TestNotebook();
var
  nb: TFtNotebook;
  p1, p2: TFtTabPage;
  cx, cy, cw, ch: Double;
  inClose: Boolean;
  tabIdx: Integer;
begin
  nb := TFtNotebook.Create(nil);
  try
    nb.X := 10; nb.Y := 10; nb.Width := 400; nb.Height := 300;
    p1 := nb.AddTab('General', False);
    p2 := nb.AddTab('Settings', True);
    nb.AddTab('About', False);

    AssertEquals('Page count is 3', 3, nb.PageCount);
    AssertEquals('Active index defaults to 0', 0, nb.ActiveIndex);
    AssertTrue('First page is visible', p1.Visible);
    AssertFalse('Second page is not visible', p2.Visible);

    nb.ActiveIndex := 1;
    AssertEquals('Active index is 1', 1, nb.ActiveIndex);
    AssertFalse('First page is now hidden', p1.Visible);
    AssertTrue('Second page is now visible', p2.Visible);
    AssertEquals('Tab 2 title', 'Settings', nb.Pages[1].Title);
    AssertTrue('Tab 2 is closeable', nb.Pages[1].Closeable);

    // Test close button hit testing and click closing
    AssertTrue('GetCloseButtonRect for Settings tab', nb.GetCloseButtonRect(1, cx, cy, cw, ch));
    tabIdx := nb.TabIndexAt(Round(cx + cw * 0.5), Round(cy + ch * 0.5), inClose);
    AssertEquals('Hit tab index is 1', 1, tabIdx);
    AssertTrue('Hit inClose is True', inClose);

    nb.MouseDown(Round(cx + cw * 0.5), Round(cy + ch * 0.5), 1);
    nb.MouseUp(Round(cx + cw * 0.5), Round(cy + ch * 0.5), 1);
    AssertEquals('Page count after close click is 2', 2, nb.PageCount);
    AssertEquals('Tab 0 is still General', 'General', nb.Pages[0].Title);
    AssertEquals('Tab 1 is now About', 'About', nb.Pages[1].Title);

    nb.Clear();
    AssertEquals('Page count after clear is 0', 0, nb.PageCount);
    AssertEquals('Active index after clear is -1', -1, nb.ActiveIndex);
  finally
    nb.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestNotebookScrollingAndConstraints();
var
  nb: TFtNotebook;
  i: Integer;
  tabW: Double;
  buf: array[0..399, 0..599] of UInt32;
  canvas: TFtCanvas;
  bx, by, bw, bh: Double;
  prevOffset: Double;
begin
  nb := TFtNotebook.Create(nil);
  try
    nb.X := 10; nb.Y := 10; nb.Width := 400; nb.Height := 300;

    // 1. Default constraint values
    AssertEquals('Default MaxTabWidth is 200.0', 200.0, nb.MaxTabWidth);
    AssertEquals('Default MinTabWidth is 70.0', 70.0, nb.MinTabWidth);
    AssertEquals('Default ScrollOffset is 0.0', 0.0, nb.ScrollOffset);
    AssertFalse('Default ScrollButtonsVisible is False', nb.ScrollButtonsVisible);

    // 2. MaxTabWidth clamping with long title
    nb.AddTab('This is an extremely long tab title designed to exceed the maximum width constraint', False);
    tabW := nb.CalculateTabWidth(0);
    AssertTrue('Calculated tab width <= MaxTabWidth', tabW <= nb.MaxTabWidth);
    AssertEquals('Calculated tab width clamped to MaxTabWidth', 200.0, tabW);

    // Custom MaxTabWidth
    nb.MaxTabWidth := 140.0;
    AssertEquals('MaxTabWidth updated to 140.0', 140.0, nb.MaxTabWidth);
    tabW := nb.CalculateTabWidth(0);
    AssertEquals('Tab width clamped to new MaxTabWidth 140.0', 140.0, tabW);

    // MinTabWidth clamping with short title
    nb.AddTab('A', False);
    tabW := nb.CalculateTabWidth(1);
    AssertEquals('Tab width clamped to MinTabWidth 70.0', 70.0, tabW);

    nb.Clear();
    nb.MaxTabWidth := 200.0;

    // 3. Overflow and scroll buttons visibility
    // With nb.Width = 400, adding 10 tabs of width ~120 will total ~1240px > 400px
    for i := 1 to 10 do
      nb.AddTab('Workspace Tab ' + IntToStr(i), True);

    AssertEquals('Page count is 10', 10, nb.PageCount);
    AssertTrue('ScrollButtonsVisible is True when tabs overflow', nb.ScrollButtonsVisible);
    AssertTrue('MaxScrollOffset > 0', nb.MaxScrollOffset > 0.0);
    AssertEquals('Initial ScrollOffset is 0.0', 0.0, nb.ScrollOffset);

    // 4. Scroll button rects
    AssertTrue('GetLeftScrollButtonRect succeeds', nb.GetLeftScrollButtonRect(bx, by, bw, bh));
    AssertTrue('Left scroll button width > 0', bw > 0.0);
    AssertTrue('GetRightScrollButtonRect succeeds', nb.GetRightScrollButtonRect(bx, by, bw, bh));
    AssertTrue('Right scroll button width > 0', bw > 0.0);

    // 5. ScrollBy and bounds clamping
    nb.ScrollBy(100.0);
    AssertEquals('ScrollOffset after ScrollBy(100) is 100.0', 100.0, nb.ScrollOffset);

    nb.ScrollBy(-40.0);
    AssertEquals('ScrollOffset after ScrollBy(-40) is 60.0', 60.0, nb.ScrollOffset);

    nb.ScrollOffset := 999999.0;
    AssertEquals('ScrollOffset clamped to MaxScrollOffset', nb.MaxScrollOffset, nb.ScrollOffset);

    nb.ScrollOffset := -50.0;
    AssertEquals('ScrollOffset clamped to 0.0', 0.0, nb.ScrollOffset);

    // 6. Mouse wheel scrolling over tab strip
    // MouseDown with button 5 (wheel right/down)
    nb.MouseDown(50, 15, 5);
    AssertTrue('Wheel right increased ScrollOffset', nb.ScrollOffset > 0.0);
    prevOffset := nb.ScrollOffset;

    // MouseDown with button 4 (wheel left/up)
    nb.MouseDown(50, 15, 4);
    AssertTrue('Wheel left decreased ScrollOffset', nb.ScrollOffset < prevOffset);

    // 7. Clicking scroll buttons
    nb.ScrollOffset := 0.0;
    nb.GetRightScrollButtonRect(bx, by, bw, bh);
    nb.MouseDown(Round(bx + bw * 0.5), Round(by + bh * 0.5), 1);
    nb.MouseUp(Round(bx + bw * 0.5), Round(by + bh * 0.5), 1);
    AssertTrue('Clicking right scroll button scrolled right', nb.ScrollOffset > 0.0);

    prevOffset := nb.ScrollOffset;
    nb.GetLeftScrollButtonRect(bx, by, bw, bh);
    nb.MouseDown(Round(bx + bw * 0.5), Round(by + bh * 0.5), 1);
    nb.MouseUp(Round(bx + bw * 0.5), Round(by + bh * 0.5), 1);
    AssertTrue('Clicking left scroll button scrolled left', nb.ScrollOffset < prevOffset);

    // 8. EnsureTabVisible
    nb.ScrollOffset := 0.0;
    nb.EnsureTabVisible(9);
    AssertTrue('EnsureTabVisible for last tab scrolled right', nb.ScrollOffset > 0.0);

    nb.EnsureTabVisible(0);
    AssertEquals('EnsureTabVisible for first tab returned to 0.0', 0.0, nb.ScrollOffset);

    // 9. Drawing with clipped tabs and ellipsis
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 600, 400);
    try
      nb.Draw(canvas);
    finally
      canvas.Free();
    end;
  finally
    nb.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestSplitter();
var
  spl: TFtSplitter;
  pane1, pane2: TFtContainer;
begin
  spl := TFtSplitter.Create(nil);
  pane1 := TFtContainer.Create(spl);
  pane2 := TFtContainer.Create(spl);
  try
    spl.X := 0; spl.Y := 0; spl.Width := 600; spl.Height := 400;
    spl.Orientation := ftoHorizontal;
    spl.SetPanes(pane1, pane2);

    AssertEquals('Splitter orientation is horizontal', Ord(ftoHorizontal), Ord(spl.Orientation));
    AssertNotNull('Pane1 assigned', spl.Pane1);
    AssertNotNull('Pane2 assigned', spl.Pane2);

    spl.SetSplitterRatio(0.4);
    AssertTrue('SplitterPos is ~240 (40% of 600)', Abs(spl.SplitterPos - 237.6) < 5.0);

    spl.Orientation := ftoVertical;
    AssertEquals('Splitter orientation changed to vertical', Ord(ftoVertical), Ord(spl.Orientation));

    // Test standalone splitter HitTest
    spl.Orientation := ftoHorizontal;
    spl.SetPanes(nil, nil);
    spl.SplitterPos := 180;
    spl.SplitterSize := 4.0;
    AssertNotNull('Hit inside splitter bar returns splitter', spl.HitTest(181, 50));
    AssertNull('Hit to the left of splitter bar returns nil', spl.HitTest(50, 50));
    AssertNull('Hit to the right of splitter bar returns nil', spl.HitTest(300, 50));
  finally
    spl.Free();
  end;
end;

var
  g_TestTreeViewSelectCount: Integer = 0;
  g_TestTreeViewLastSelectedNode: Pointer = nil;

procedure TestTreeViewSelectCallback(Sender: Pointer; Node: Pointer; UserData: Pointer); cdecl;
begin
  Inc(g_TestTreeViewSelectCount);
  g_TestTreeViewLastSelectedNode := Node;
end;

procedure TFtDesktopWidgetsTest.TestTreeView();
var
  tv: TFtTreeView;
  docs, pics, work: TFtTreeNode;
begin
  tv := TFtTreeView.Create(nil);
  try
    tv.X := 0; tv.Y := 0; tv.Width := 250; tv.Height := 400;
    docs := tv.AddNode('Documents');
    pics := tv.AddNode('Pictures');

    AssertEquals('Root has 2 children', 2, tv.Root.ChildCount);
    AssertEquals('First node text', 'Documents', docs.Text);
    AssertEquals('Second node text', 'Pictures', pics.Text);
    AssertEquals('Docs level is 0', 0, docs.Level);

    work := docs.AddChild('Work');
    docs.AddChild('Personal');

    AssertEquals('Docs has 2 children', 2, docs.ChildCount);
    AssertEquals('Work level is 1', 1, work.Level);
    AssertTrue('Docs has children', docs.HasChildren());
    AssertFalse('Work has no children', work.HasChildren());

    docs.Expanded := True;
    tv.RebuildVisibleNodes();

    tv.SelectedNode := work;
    AssertTrue('Selected node is work', tv.SelectedNode = work);

    g_TestTreeViewSelectCount := 0;
    g_TestTreeViewLastSelectedNode := nil;
    tv.OnSelectCb := @TestTreeViewSelectCallback;

    // Simulate clicking on the first item text (Documents, index 0, y in range [6..30])
    tv.MouseDown(50, 15, 1);
    AssertEquals('Click on node triggers select callback', 1, g_TestTreeViewSelectCount);
    AssertTrue('First node selected', tv.SelectedNode = docs);

    // Simulate re-clicking on the already selected item
    tv.MouseDown(50, 15, 1);
    AssertEquals('Re-clicking same node re-triggers select callback', 2, g_TestTreeViewSelectCount);

    tv.Clear();
    AssertEquals('Root has 0 children after clear', 0, tv.Root.ChildCount);
  finally
    tv.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestTable();
var
  tbl: TFtTable;
  testBmp: TFloriaImage;
begin
  tbl := TFtTable.Create(nil);
  testBmp := TFloriaImage.Create(16, 16);
  try
    tbl.X := 0; tbl.Y := 0; tbl.Width := 500; tbl.Height := 300;
    tbl.AddColumn('ID', 60.0, fttaCenter);
    tbl.AddColumn('Name', 180.0, fttaLeft);
    tbl.AddColumn('Price', 100.0, fttaRight);

    AssertEquals('Column count is 3', 3, tbl.ColumnCount);
    AssertEquals('Column 0 title', 'ID', tbl.Columns[0].Title);
    AssertEquals('Column 1 width', 180.0, tbl.Columns[1].Width);
    AssertEquals('Column 2 align is fttaRight', Ord(fttaRight), Ord(tbl.Columns[2].Alignment));

    // Test Column Icon
    tbl.SetColumnIcon(0, testBmp);
    AssertTrue('Column icon assigned', tbl.GetColumnIcon(0) = testBmp);

    tbl.AddRow(['1', 'Mechanical Keyboard', '$89.99']);
    tbl.AddRow(['2', 'Gaming Mouse', '$49.99']);

    AssertEquals('Row count is 2', 2, tbl.RowCount);
    AssertEquals('Cell (0, 0)', '1', tbl.GetCell(0, 0));
    AssertEquals('Cell (0, 1)', 'Mechanical Keyboard', tbl.GetCell(0, 1));
    AssertEquals('Cell (1, 2)', '$49.99', tbl.GetCell(1, 2));

    // Test Cell Icon
    tbl.SetCellIcon(0, 1, testBmp);
    AssertTrue('Cell icon assigned', tbl.GetCellIcon(0, 1) = testBmp);

    tbl.SetCell(1, 1, 'Wireless Mouse');
    AssertEquals('Updated Cell (1, 1)', 'Wireless Mouse', tbl.GetCell(1, 1));

    tbl.SelectedRow := 1;
    AssertEquals('Selected row is 1', 1, tbl.SelectedRow);

    tbl.DeleteRow(0);
    AssertEquals('Row count after delete is 1', 1, tbl.RowCount);
    AssertEquals('Remaining row item', 'Wireless Mouse', tbl.GetCell(0, 1));

    tbl.Clear();
    AssertEquals('Row count after clear is 0', 0, tbl.RowCount);
  finally
    testBmp.Free();
    tbl.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestTableScrollToBottomReachesLastRow();
var
  tbl: TFtTable;
  i: Integer;
  expectedMax: Double;
begin
  tbl := TFtTable.Create(nil);
  try
    tbl.SetBounds(0, 0, 400, 228);
    tbl.HeaderHeight := 28.0;
    tbl.RowHeight := 26.0;
    tbl.AddColumn('Name', 250.0, fttaLeft);

    for i := 0 to 39 do
      tbl.AddRow(['item_' + IntToStr(i)]);

    { Body viewport = 228 - 28 = 200; ContentHeight = 40 * 26 = 1040 -> max = 840 }
    AssertTrue('Table vertical scrollbar visible', tbl.VScrollBar.Visible);
    expectedMax := (40 * 26.0) - 200.0;
    AssertEquals('Table VScrollBar Max accounts for header height', expectedMax, tbl.VScrollBar.Max, 0.01);

    tbl.ScrollY := tbl.VScrollBar.Max;
    AssertEquals('Table ScrollY reaches full max without header cutoff', expectedMax, tbl.ScrollY, 0.01);
    AssertEquals('Table VScrollBar Value matches ScrollY at bottom', expectedMax, tbl.VScrollBar.Value, 0.01);

    { Scroll back to top and use ScrollIntoView on last row }
    tbl.ScrollY := 0.0;
    tbl.ScrollIntoView(39);
    AssertEquals('ScrollIntoView(lastRow) reaches full bottom', expectedMax, tbl.ScrollY, 0.01);

    { Add wide column to trigger horizontal scrollbar -> viewport height shrinks by hBar }
    tbl.AddColumn('Extra', 500.0, fttaLeft);
    AssertTrue('Table horizontal scrollbar visible', tbl.HScrollBar.Visible);
    expectedMax := (40 * 26.0) - tbl.GetScrollViewportHeight();
    tbl.ScrollY := tbl.VScrollBar.Max;
    AssertEquals('Table ScrollY reaches full bottom with HScrollBar visible', expectedMax, tbl.ScrollY, 0.01);
  finally
    tbl.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestIconViewScrollToBottomReachesLastRow();
var
  iv: TFtIconView;
  i: Integer;
begin
  iv := TFtIconView.Create(nil);
  try
    { At Width=320, PaddingX=8, ItemWidth=96, SpacingX=8: 3 cols before VScrollBar, 2 cols once VScrollBar appears }
    iv.SetBounds(0, 0, 320, 360);
    for i := 0 to 19 do
      iv.AddItem('file_' + IntToStr(i));

    AssertTrue('IconView vertical scrollbar visible', iv.VScrollBar.Visible);
    iv.ScrollY := iv.VScrollBar.Max;
    AssertEquals('IconView ScrollY reaches VScrollBar.Max cleanly', iv.VScrollBar.Max, iv.ScrollY, 0.01);

    iv.ScrollY := 0.0;
    iv.ScrollIntoView(19);
    AssertEquals('IconView ScrollIntoView(lastItem) reaches bottom', iv.VScrollBar.Max, iv.ScrollY, 0.01);
  finally
    iv.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestTableMultiSelect();
var
  tbl: TFtTable;
  rows: TIntegerDynArray;
begin
  tbl := TFtTable.Create(nil);
  try
    tbl.X := 0; tbl.Y := 0; tbl.Width := 500; tbl.Height := 300;
    tbl.AddColumn('ID', 60.0, fttaCenter);
    tbl.AddColumn('Name', 180.0, fttaLeft);

    tbl.AddRow(['1', 'Item 1']);
    tbl.AddRow(['2', 'Item 2']);
    tbl.AddRow(['3', 'Item 3']);
    tbl.AddRow(['4', 'Item 4']);
    tbl.AddRow(['5', 'Item 5']);

    // 1. Initial defaults (MultiSelect = False)
    AssertFalse('Default MultiSelect is False', tbl.MultiSelect);
    AssertEquals('Default SelectedRow is -1', -1, tbl.SelectedRow);
    AssertEquals('Default selected count is 0', 0, tbl.GetSelectedRowCount());

    // Single-selection behavior
    tbl.SelectedRow := 1;
    AssertEquals('SelectedRow is 1', 1, tbl.SelectedRow);
    AssertTrue('Row 1 is selected', tbl.IsRowSelected(1));
    AssertFalse('Row 0 is not selected', tbl.IsRowSelected(0));
    AssertEquals('Selected count is 1', 1, tbl.GetSelectedRowCount());
    rows := tbl.GetSelectedRows();
    AssertEquals('Selected rows length is 1', 1, Length(rows));
    AssertEquals('Selected row index is 1', 1, rows[0]);

    // 2. Enable MultiSelect
    tbl.MultiSelect := True;
    AssertTrue('MultiSelect is True', tbl.MultiSelect);
    AssertTrue('Row 1 remains selected after enabling MultiSelect', tbl.IsRowSelected(1));

    // Programmatically add row 3
    tbl.SetRowSelected(3, True);
    AssertTrue('Row 3 is selected', tbl.IsRowSelected(3));
    AssertTrue('Row 1 is still selected', tbl.IsRowSelected(1));
    AssertEquals('Selected count is 2', 2, tbl.GetSelectedRowCount());
    rows := tbl.GetSelectedRows();
    AssertEquals('Selected rows length is 2', 2, Length(rows));
    AssertEquals('Row 1 in list', 1, rows[0]);
    AssertEquals('Row 3 in list', 3, rows[1]);

    // Programmatically unselect row 1
    tbl.SetRowSelected(1, False);
    AssertFalse('Row 1 unselected', tbl.IsRowSelected(1));
    AssertTrue('Row 3 remains selected', tbl.IsRowSelected(3));
    AssertEquals('Selected count is 1', 1, tbl.GetSelectedRowCount());

    // 3. SelectAll()
    tbl.SelectAll();
    AssertEquals('All 5 rows selected', 5, tbl.GetSelectedRowCount());
    AssertTrue('Row 0 selected', tbl.IsRowSelected(0));
    AssertTrue('Row 4 selected', tbl.IsRowSelected(4));

    // 4. ClearSelection()
    tbl.ClearSelection();
    AssertEquals('Selected count is 0 after ClearSelection', 0, tbl.GetSelectedRowCount());
    AssertEquals('SelectedRow is -1 after ClearSelection', -1, tbl.SelectedRow);
    AssertFalse('Row 0 not selected', tbl.IsRowSelected(0));

    // 5. Mouse interactions
    // Regular click on row 2 (no modifiers)
    FtSetKeyboardModifiers(0);
    tbl.MouseDown(10, Round(tbl.Y + tbl.HeaderHeight + 2.5 * tbl.RowHeight), 1);
    AssertEquals('SelectedRow is 2 after click', 2, tbl.SelectedRow);
    AssertTrue('Row 2 is selected', tbl.IsRowSelected(2));
    AssertEquals('Only 1 row selected', 1, tbl.GetSelectedRowCount());

    // Ctrl + Click on row 4 (toggle on)
    FtSetKeyboardModifiers(FT_KEY_MOD_CONTROL);
    tbl.MouseDown(10, Round(tbl.Y + tbl.HeaderHeight + 4.5 * tbl.RowHeight), 1);
    AssertTrue('Row 2 remains selected', tbl.IsRowSelected(2));
    AssertTrue('Row 4 is selected', tbl.IsRowSelected(4));
    AssertEquals('Selected count is 2 after Ctrl+Click', 2, tbl.GetSelectedRowCount());

    // Ctrl + Click on row 2 (toggle off)
    tbl.MouseDown(10, Round(tbl.Y + tbl.HeaderHeight + 2.5 * tbl.RowHeight), 1);
    AssertFalse('Row 2 toggled off', tbl.IsRowSelected(2));
    AssertTrue('Row 4 still selected', tbl.IsRowSelected(4));
    AssertEquals('Selected count is 1 after Ctrl+Click off', 1, tbl.GetSelectedRowCount());

    // Regular click on row 1 resets selection and sets anchor
    FtSetKeyboardModifiers(0);
    tbl.MouseDown(10, Round(tbl.Y + tbl.HeaderHeight + 1.5 * tbl.RowHeight), 1);
    AssertTrue('Row 1 is selected', tbl.IsRowSelected(1));
    AssertFalse('Row 4 is unselected', tbl.IsRowSelected(4));
    AssertEquals('Selected count is 1 after fresh click', 1, tbl.GetSelectedRowCount());

    // Shift + Click on row 3 (range from anchor 1 to 3: rows 1, 2, 3)
    FtSetKeyboardModifiers(FT_KEY_MOD_SHIFT);
    tbl.MouseDown(10, Round(tbl.Y + tbl.HeaderHeight + 3.5 * tbl.RowHeight), 1);
    AssertTrue('Row 1 in range', tbl.IsRowSelected(1));
    AssertTrue('Row 2 in range', tbl.IsRowSelected(2));
    AssertTrue('Row 3 in range', tbl.IsRowSelected(3));
    AssertFalse('Row 0 not in range', tbl.IsRowSelected(0));
    AssertFalse('Row 4 not in range', tbl.IsRowSelected(4));
    AssertEquals('Selected count is 3 after Shift+Click', 3, tbl.GetSelectedRowCount());

    // 6. Keyboard interactions
    // Escape key clears selection
    FtSetKeyboardModifiers(0);
    tbl.KeyDown($FF1B, 0, '');
    AssertEquals('Escape clears selection', 0, tbl.GetSelectedRowCount());

    // Ctrl + A selects all
    tbl.KeyDown($61, FT_KEY_MOD_CONTROL, 'a');
    AssertEquals('Ctrl+A selects all 5 rows', 5, tbl.GetSelectedRowCount());

    // Space toggles selection of current focused row
    tbl.SelectedRow := 2;
    AssertTrue('Row 2 selected initially', tbl.IsRowSelected(2));
    tbl.KeyDown($0020, 0, ' ');
    AssertFalse('Row 2 deselected after Space toggle', tbl.IsRowSelected(2));
    tbl.KeyDown($0020, 0, ' ');
    AssertTrue('Row 2 reselected after Space toggle', tbl.IsRowSelected(2));

    // Shift + Down extends selection
    tbl.ClearSelection();
    tbl.SelectedRow := 1;
    FtSetKeyboardModifiers(FT_KEY_MOD_SHIFT);
    tbl.KeyDown($FF54, FT_KEY_MOD_SHIFT, '');
    AssertEquals('Shift+Down selected 2 rows', 2, tbl.GetSelectedRowCount());
    AssertTrue('Row 1 selected', tbl.IsRowSelected(1));
    AssertTrue('Row 2 selected', tbl.IsRowSelected(2));

    // Ctrl + Down moves focus without altering selection
    FtSetKeyboardModifiers(FT_KEY_MOD_CONTROL);
    tbl.KeyDown($FF54, FT_KEY_MOD_CONTROL, '');
    AssertEquals('Focus moved to row 3', 3, tbl.SelectedRow);
    AssertEquals('Selection unchanged with Ctrl+Down', 2, tbl.GetSelectedRowCount());
    AssertFalse('Row 3 not selected yet', tbl.IsRowSelected(3));

    // 7. Marquee drag selection
    FtSetKeyboardModifiers(0);
    tbl.ClearSelection();
    tbl.MouseDown(10, Round(tbl.Y + tbl.HeaderHeight + 0.5 * tbl.RowHeight), 1);
    tbl.MouseMove(200, Round(tbl.Y + tbl.HeaderHeight + 2.5 * tbl.RowHeight));
    tbl.MouseUp(200, Round(tbl.Y + tbl.HeaderHeight + 2.5 * tbl.RowHeight), 1);
    AssertTrue('Row 0 selected by marquee drag', tbl.IsRowSelected(0));
    AssertTrue('Row 1 selected by marquee drag', tbl.IsRowSelected(1));
    AssertTrue('Row 2 selected by marquee drag', tbl.IsRowSelected(2));
    AssertFalse('Row 4 not selected by marquee drag', tbl.IsRowSelected(4));

    // 8. Toggle MultiSelect back to False (collapses selection)
    tbl.MultiSelect := False;
    AssertFalse('MultiSelect toggled off', tbl.MultiSelect);
    AssertEquals('Selection collapsed to at most 1', 1, tbl.GetSelectedRowCount());

    // 8. DeleteRow consistency
    tbl.ClearSelection();
    tbl.SelectedRow := 2; // selects row 2
    tbl.DeleteRow(0); // deleting row 0 shifts row 2 to row 1
    AssertEquals('SelectedRow shifted to 1 after deleting row 0', 1, tbl.SelectedRow);
    AssertTrue('Shifted row 1 is selected', tbl.IsRowSelected(1));
  finally
    FtSetKeyboardModifiers(0);
    tbl.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestTableColumnResizeAndHints();
var
  tbl: TFtTable;
  effHint: string;
begin
  tbl := TFtTable.Create(nil);
  try
    tbl.X := 0; tbl.Y := 0; tbl.Width := 500; tbl.Height := 300;
    tbl.AddColumn('ID', 60.0, fttaCenter);
    tbl.AddColumn('Name', 120.0, fttaLeft);
    tbl.AddColumn('Price', 100.0, fttaRight);

    // 1. Initial Defaults
    AssertTrue('AllowColumnResize is True by default', tbl.AllowColumnResize);
    AssertTrue('Column 0 Resizable is True by default', tbl.Columns[0].Resizable);
    AssertEquals('Column 0 MinWidth default is 30.0', 30.0, tbl.Columns[0].MinWidth);
    AssertEquals('Column 0 MaxWidth default is 0.0', 0.0, tbl.Columns[0].MaxWidth);
    AssertEquals('Cursor normal is default', FT_CURSOR_DEFAULT, tbl.GetCursor());

    // 2. Divider Hit Testing
    // Column 0 right divider is at 1 + 60 = 61.
    // AX within 57..65 and AY in header (0..28) should hit column 0
    AssertEquals('Hit divider at X=61', 0, tbl.GetResizeDividerAt(61, 14));
    AssertEquals('Hit divider at X=64', 0, tbl.GetResizeDividerAt(64, 14));
    AssertEquals('Hit divider at X=58', 0, tbl.GetResizeDividerAt(58, 14));
    AssertEquals('Miss divider at X=50', -1, tbl.GetResizeDividerAt(50, 14));
    // Outside header: Y = 40 (in row area)
    AssertEquals('Miss divider when outside header', -1, tbl.GetResizeDividerAt(61, 40));

    // Column 1 right divider is at 61 + 120 = 181
    AssertEquals('Hit divider at X=181', 1, tbl.GetResizeDividerAt(181, 14));

    // When AllowColumnResize is False
    tbl.AllowColumnResize := False;
    AssertEquals('No hit when AllowColumnResize is False', -1, tbl.GetResizeDividerAt(61, 14));
    tbl.AllowColumnResize := True;

    // When Column Resizable is False
    tbl.Columns[0].Resizable := False;
    AssertEquals('No hit when column Resizable is False', -1, tbl.GetResizeDividerAt(61, 14));
    tbl.Columns[0].Resizable := True;

    // 3. Cursor on hover
    tbl.MouseMove(61, 14);
    AssertEquals('Cursor is SIZE_H when hovering divider', FT_CURSOR_SIZE_H, tbl.GetCursor());
    tbl.MouseMove(20, 14); // in column header body, not near divider
    AssertEquals('Cursor reverts when not hovering divider', FT_CURSOR_DEFAULT, tbl.GetCursor());

    // 4. Interactive Column Dragging
    // Mouse down at divider 0
    tbl.MouseDown(61, 14, 1);
    AssertEquals('Cursor is SIZE_H during drag', FT_CURSOR_SIZE_H, tbl.GetCursor());
    // Drag to right by 30px (AX = 91)
    tbl.MouseMove(91, 14);
    AssertEquals('Column 0 resized to 90.0', 90.0, tbl.Columns[0].Width);
    // Drag to left past MinWidth (AX = 10, start was 61 with width 60, target 60 + (10 - 61) = 9)
    tbl.MouseMove(10, 14);
    AssertEquals('Column 0 clamped to MinWidth 30.0', 30.0, tbl.Columns[0].Width);
    // Set MaxWidth and drag to right
    tbl.Columns[0].MaxWidth := 100.0;
    tbl.MouseMove(200, 14);
    AssertEquals('Column 0 clamped to MaxWidth 100.0', 100.0, tbl.Columns[0].Width);
    // Release mouse
    tbl.MouseUp(200, 14, 1);
    AssertEquals('Width preserved after MouseUp', 100.0, tbl.Columns[0].Width);

    // 5. AutoFitColumn
    tbl.Clear();
    tbl.AddRow(['1', 'Very Long Mechanical Ergonomic Custom Keyboard', '$199.99']);
    tbl.Columns[1].Width := 40.0;
    tbl.AutoFitColumn(1);
    AssertTrue('AutoFit widened Column 1 to fit long text', tbl.Columns[1].Width > 200.0);

    // 6. Cell and Header Long Text Hover Hint
    // When text is truncated by narrow column width
    tbl.Columns[1].Width := 50.0;
    // Mouse hover over cell (0, 1) -> row 0 starts at Y=28, height 26, so Y=35. Column 1 starts at X=101.
    tbl.MouseMove(110, 35);
    effHint := tbl.GetEffectiveHint();
    AssertEquals('Cell hover hint returns full text when truncated', 'Very Long Mechanical Ergonomic Custom Keyboard', effHint);

    // When column is widened so text comfortably fits
    tbl.Columns[1].Width := 600.0;
    tbl.MouseMove(110, 35);
    effHint := tbl.GetEffectiveHint();
    AssertEquals('Cell hover hint is empty when text fits without clipping', '', effHint);

    // Header hover hint
    tbl.Columns[0].Width := 30.0;
    tbl.Columns[0].Title := 'Very Long Column Header Title';
    tbl.MouseMove(15, 14);
    effHint := tbl.GetEffectiveHint();
    AssertEquals('Header hover hint returns full title when truncated', 'Very Long Column Header Title', effHint);
  finally
    tbl.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestDynamicContainerRenderArea();
var
  cont: TFtContainer;
  child: TFtWidget;
  rx, ry, rw, rh, rrad: Double;
  px, py, pw, ph, prad: Double;
begin
  cont := TFtContainer.Create(nil);
  try
    cont.X := 50;
    cont.Y := 60;
    cont.Width := 300;
    cont.Height := 200;
    cont.DrawFrame := True;
    cont.SetPadding(0.0, 0.0);
    cont.CornerRadius := 10.0;

    // Test render area calculation
    cont.GetRenderArea(rx, ry, rw, rh, rrad);
    AssertEquals('Render area X', 51.0, rx);
    AssertEquals('Render area Y', 61.0, ry);
    AssertEquals('Render area W', 298.0, rw);
    AssertEquals('Render area H', 198.0, rh);
    AssertEquals('Inner Radius (10 - 1 bw)', 9.0, rrad);

    // Test child querying parent render area
    child := TFtWidget.Create(cont);
    AssertTrue('Child queries parent render area', child.GetParentRenderArea(px, py, pw, ph, prad));
    AssertEquals('Child parent X', rx, px);
    AssertEquals('Child parent Y', ry, py);
    AssertEquals('Child parent Radius', 9.0, prad);

    // Test with 0 radius (sharp corners)
    cont.CornerRadius := 0.0;
    AssertEquals('Inner radius is 0 when corner radius is 0', 0.0, cont.GetInnerRadius());
    cont.GetRenderArea(rx, ry, rw, rh, rrad);
    AssertEquals('Render area radius is 0', 0.0, rrad);
  finally
    cont.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestCanvasRoundedRectClipping();
var
  buf: array[0..99, 0..99] of TBgraPixel;
  canvas: TFtCanvasCPU;
  pBuf: PBgraPixel;
  x, y: Integer;
  centerPix, cornerPix: TBgraPixel;
begin
  pBuf := @buf[0, 0];
  // Fill buffer with solid white
  for y := 0 to 99 do
    for x := 0 to 99 do
    begin
      buf[y, x].R := 255;
      buf[y, x].G := 255;
      buf[y, x].B := 255;
      buf[y, x].A := 255;
    end;

  canvas := TFtCanvasCPU.Create(pBuf, 100, 100);
  try
    // Clip to rounded rect at (10, 10, 80, 80) with radius 20.0
    canvas.PushClipRoundedRect(10.0, 10.0, 80.0, 80.0, 20.0);
    try
      // Draw a solid black rect covering the entire 100x100 area
      canvas.DrawRect(0, 0, 100, 100, 0.0, 0.0, 0.0, 1.0);
    finally
      canvas.PopClipRoundedRect();
    end;

    // Center pixel (50, 50) is inside: must be black!
    centerPix := buf[50, 50];
    AssertEquals('Center pixel R is black (0)', 0, centerPix.R);
    AssertEquals('Center pixel G is black (0)', 0, centerPix.G);
    AssertEquals('Center pixel B is black (0)', 0, centerPix.B);

    // Corner pixel (11, 11) is in the top-left corner wedge outside the curve:
    // Distance from arc center (30, 30) is sqrt((30-11.5)^2 + (30-11.5)^2) = 26.16 > 20.0
    // So pixel (11, 11) MUST remain white!
    cornerPix := buf[11, 11];
    AssertEquals('Corner pixel R is preserved white (255)', 255, cornerPix.R);
    AssertEquals('Corner pixel G is preserved white (255)', 255, cornerPix.G);
    AssertEquals('Corner pixel B is preserved white (255)', 255, cornerPix.B);

    // Pixel at (50, 10) (top edge straight section) is inside: must be black!
    AssertEquals('Top edge pixel R is black (0)', 0, buf[10, 50].R);

    // Pixel outside the 80x80 box at (5, 5) must be white (clipped by rect clip)
    AssertEquals('Outside rect pixel R is white (255)', 255, buf[5, 5].R);
  finally
    canvas.Free();
  end;
end;

var
  gWindowButtonClicked: Boolean = False;

procedure OnTestWindowButtonClick(Sender: Pointer; UserData: Pointer); cdecl;
begin
  gWindowButtonClicked := True;
end;

procedure TFtDesktopWidgetsTest.TestWindowButton();
var
  btn: TFtWindowButton;
  canvas: TFtCanvasCPU;
  k: TFtWindowButtonKind;
  s: TFtWindowButtonStyle;
  rawBuf: array of Byte;
begin
  btn := TFtWindowButton.Create(nil);
  try
    AssertEquals('Element type', 'windowbutton', btn.GetElementType());
    AssertEquals('Default kind is close', Ord(ftwbClose), Ord(btn.Kind));
    AssertEquals('Default style is circle', Ord(ftwsCircle), Ord(btn.Style));
    AssertEquals('Default width 16', 16, btn.Width);
    AssertEquals('Default height 16', 16, btn.Height);
    AssertEquals('Normal pseudo-class', '', btn.GetStatePseudoClass());

    // Transition configuration
    AssertEquals('Default transition duration is 180ms', 180, btn.TransitionDuration);
    btn.TransitionDuration := 250;
    AssertEquals('Custom transition duration 250ms', 250, btn.TransitionDuration);
    AssertEquals('Initial hover progress is 0.0', 0, Round(btn.HoverProgress * 100));

    // Kinds
    btn.Kind := ftwbMinimize;
    AssertEquals('Kind minimize', Ord(ftwbMinimize), Ord(btn.Kind));
    btn.Kind := ftwbMaximize;
    AssertEquals('Kind maximize (Mac chevron)', Ord(ftwbMaximize), Ord(btn.Kind));
    btn.Kind := ftwbRestore;
    AssertEquals('Kind restore (Mac chevron)', Ord(ftwbRestore), Ord(btn.Kind));
    btn.Kind := ftwbAdd;
    AssertEquals('Kind add', Ord(ftwbAdd), Ord(btn.Kind));

    // Styles
    btn.Style := ftwsSquircle;
    AssertEquals('Style squircle', Ord(ftwsSquircle), Ord(btn.Style));
    btn.Style := ftwsSquare;
    AssertEquals('Style square', Ord(ftwsSquare), Ord(btn.Style));
    btn.Style := ftwsCircle;

    // Mouse events
    gWindowButtonClicked := False;
    btn.OnClick := @OnTestWindowButtonClick;
    btn.X := 10;
    btn.Y := 10;
    btn.Width := 20;
    btn.Height := 20;

    btn.MouseEnter();
    AssertEquals('State hover', Ord(ftbsHovered), Ord(btn.State));
    AssertEquals('Hover pseudo-class', ':hover', btn.GetStatePseudoClass());

    btn.MouseDown(15, 15, 1);
    AssertEquals('State pressed', Ord(ftbsPressed), Ord(btn.State));
    AssertEquals('Active pseudo-class', ':active', btn.GetStatePseudoClass());

    btn.MouseUp(15, 15, 1);
    AssertTrue('Click callback invoked', gWindowButtonClicked);
    AssertEquals('State back to hover', Ord(ftbsHovered), Ord(btn.State));

    btn.MouseLeave();
    AssertEquals('State normal after leave', Ord(ftbsNormal), Ord(btn.State));

    // Disabled state
    btn.Enabled := False;
    AssertEquals('Disabled pseudo-class', ':disabled', btn.GetStatePseudoClass());
    AssertEquals('Disabled resets hover progress', 0, Round(btn.HoverProgress * 100));
    btn.Enabled := True;

    // Direct rendering test for all kinds and styles in Canvas with hover transitions
    SetLength(rawBuf, 64 * 64 * 4);
    canvas := TFtCanvasCPU.Create(@rawBuf[0], 64, 64);
    try
      for s := Low(TFtWindowButtonStyle) to High(TFtWindowButtonStyle) do
        for k := Low(TFtWindowButtonKind) to High(TFtWindowButtonKind) do
        begin
          // Normal, mid-transition, full hover, and pressed states in Light and Dark
          TFtWindowButton.DrawWindowButton(canvas, 4, 4, 24, 24, k, s, ftbsNormal, False, 0.0, 0.0);
          TFtWindowButton.DrawWindowButton(canvas, 4, 4, 24, 24, k, s, ftbsNormal, False, 0.0, 0.5);
          TFtWindowButton.DrawWindowButton(canvas, 4, 4, 24, 24, k, s, ftbsHovered, False, 0.0, 1.0);
          TFtWindowButton.DrawWindowButton(canvas, 4, 4, 24, 24, k, s, ftbsPressed, False);
          TFtWindowButton.DrawWindowButton(canvas, 4, 4, 24, 24, k, s, ftbsNormal, True, 0.0, 0.0);
          TFtWindowButton.DrawWindowButton(canvas, 4, 4, 24, 24, k, s, ftbsNormal, True, 0.0, 0.5);
          TFtWindowButton.DrawWindowButton(canvas, 4, 4, 24, 24, k, s, ftbsHovered, True, 0.0, 1.0);
          TFtWindowButton.DrawWindowButton(canvas, 4, 4, 24, 24, k, s, ftbsPressed, True);
        end;
    finally
      canvas.Free();
    end;
  finally
    btn.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestSwitch();
var
  sw: TFtSwitch;
  rawBuf: array of Byte;
  canvas: TFtCanvasCPU;
begin
  sw := TFtSwitch.Create(nil);
  try
    AssertFalse('Default switch unchecked', sw.Checked);
    AssertEquals('Initial thumb progress 0', 0, Round(sw.ThumbProgress * 100));
    AssertEquals('Default transition duration 200ms', 200, sw.TransitionDuration);

    // Custom transition duration
    sw.TransitionDuration := 150;
    AssertEquals('Custom transition duration 150ms', 150, sw.TransitionDuration);

    // Pre-render state initialization
    sw.Checked := True;
    AssertTrue('Switch checked', sw.Checked);
    AssertEquals('Pre-render snap thumb progress 1.0', 100, Round(sw.ThumbProgress * 100));

    // Render pass
    SetLength(rawBuf, 128 * 64 * 4);
    canvas := TFtCanvasCPU.Create(@rawBuf[0], 128, 64);
    try
      sw.Draw(canvas);

      // Toggle via Click() -> transition begins
      sw.Click();
      AssertFalse('Switch unchecked after click', sw.Checked);
      AssertEquals('Pseudo-class empty after click', '', sw.GetStatePseudoClass());

      // Draw frame during animation
      sw.Draw(canvas);

      // Disable duration to test instant snap
      sw.TransitionDuration := 0;
      sw.Click(); // toggle back to Checked
      AssertTrue('Switch checked again', sw.Checked);
      AssertEquals('Thumb snaps to 1.0 when duration is 0', 100, Round(sw.ThumbProgress * 100));
      AssertEquals('Pseudo-class is :checked', ':checked', sw.GetStatePseudoClass());
    finally
      canvas.Free();
    end;
  finally
    sw.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestHints();
var
  w: TFtWidget;
  btn: TFtButton;
  wb: TFtWindowButton;
  txt: TFtLabel;
  cb: TFtCheckBox;
  rb: TFtRadioButton;
  sw: TFtSwitch;
begin
  // 1. Base TFtWidget Hint properties
  w := TFtWidget.Create(nil);
  try
    AssertEquals('Default Hint is empty', '', w.Hint);
    AssertTrue('Default ShowHint is True', w.ShowHint);
    AssertEquals('Default effective hint is empty', '', w.GetEffectiveHint());

    w.Hint := 'Tooltip content';
    AssertEquals('Effective hint returns Hint', 'Tooltip content', w.GetEffectiveHint());

    w.ShowHint := False;
    AssertEquals('ShowHint=False yields empty effective hint', '', w.GetEffectiveHint());

    w.ShowHint := True;
    w.Visible := False;
    AssertEquals('Visible=False yields empty effective hint', '', w.GetEffectiveHint());
  finally
    w.Free();
  end;

  // 2. TFtButton caption truncation & custom override
  btn := TFtButton.Create(nil);
  try
    btn.Width := 200;
    btn.Text := 'OK';
    AssertEquals('Non-truncated button caption yields empty hint', '', btn.GetEffectiveHint());

    btn.Width := 30;
    btn.Text := 'A very long button caption that exceeds width';
    AssertEquals('Truncated button caption yields full caption as hint',
                 'A very long button caption that exceeds width', btn.GetEffectiveHint());

    btn.Hint := 'Custom button override';
    AssertEquals('Custom hint overrides auto-truncated caption',
                 'Custom button override', btn.GetEffectiveHint());
  finally
    btn.Free();
  end;

  // 3. TFtWindowButton kind hints & custom override
  wb := TFtWindowButton.Create(nil);
  try
    wb.Kind := ftwbClose;
    AssertEquals('ftwbClose hint', 'Close', wb.GetEffectiveHint());

    wb.Kind := ftwbMinimize;
    AssertEquals('ftwbMinimize hint', 'Minimize', wb.GetEffectiveHint());

    wb.Kind := ftwbMaximize;
    AssertEquals('ftwbMaximize hint', 'Maximize', wb.GetEffectiveHint());

    wb.Kind := ftwbRestore;
    AssertEquals('ftwbRestore hint', 'Restore', wb.GetEffectiveHint());

    wb.Hint := 'Close Window';
    AssertEquals('Custom window button hint overrides default kind hint',
                 'Close Window', wb.GetEffectiveHint());
  finally
    wb.Free();
  end;

  // 4. TFtLabel truncation & custom override
  txt := TFtLabel.Create(nil, 'Short');
  try
    txt.Width := 200;
    AssertEquals('Non-truncated text yields empty hint', '', txt.GetEffectiveHint());

    txt.Width := 25;
    txt.Text := 'This label text exceeds twenty-five pixels';
    AssertEquals('Truncated text yields full text as hint',
                 'This label text exceeds twenty-five pixels', txt.GetEffectiveHint());

    txt.Hint := 'Information label';
    AssertEquals('Custom hint overrides label text',
                 'Information label', txt.GetEffectiveHint());
  finally
    txt.Free();
  end;

  // 5. TFtCheckBox & TFtRadioButton truncation & custom override
  cb := TFtCheckBox.Create(nil);
  try
    cb.Width := 250;
    cb.Text := 'Enable Feature';
    AssertEquals('Non-truncated checkbox yields empty hint', '', cb.GetEffectiveHint());

    cb.Width := 35;
    cb.Text := 'Very long checkbox caption overflowing boundary';
    AssertEquals('Truncated checkbox yields full caption',
                 'Very long checkbox caption overflowing boundary', cb.GetEffectiveHint());

    cb.Hint := 'Toggle setting';
    AssertEquals('Custom hint on checkbox', 'Toggle setting', cb.GetEffectiveHint());
  finally
    cb.Free();
  end;

  rb := TFtRadioButton.Create(nil);
  try
    rb.Width := 250;
    rb.Text := 'Option A';
    AssertEquals('Non-truncated radio yields empty hint', '', rb.GetEffectiveHint());

    rb.Width := 35;
    rb.Text := 'Option with long descriptive title that overflows';
    AssertEquals('Truncated radio yields full caption',
                 'Option with long descriptive title that overflows', rb.GetEffectiveHint());

    rb.Hint := 'Choose Option A';
    AssertEquals('Custom hint on radio', 'Choose Option A', rb.GetEffectiveHint());
  finally
    rb.Free();
  end;

  // 6. TFtSwitch truncation & custom override
  sw := TFtSwitch.Create(nil);
  try
    sw.Width := 250;
    sw.Text := 'Bluetooth';
    AssertEquals('Non-truncated switch caption yields empty hint', '', sw.GetEffectiveHint());

    sw.Width := 50;
    sw.Text := 'Bluetooth Power State Active';
    AssertEquals('Truncated switch caption yields full caption',
                 'Bluetooth Power State Active', sw.GetEffectiveHint());

    sw.Hint := 'Toggle Bluetooth Device';
    AssertEquals('Custom switch hint', 'Toggle Bluetooth Device', sw.GetEffectiveHint());
  finally
    sw.Free();
  end;

  // 7. Global hint delay getter and setter
  AssertEquals('Default hint delay is 500ms', 500, FtGetHintDelay());
  FtSetHintDelay(350);
  AssertEquals('Updated hint delay is 350ms', 350, FtGetHintDelay());
  FtSetHintDelay(500); // restore default

  // 8. Tooltip theme integration
  AssertTrue('Tooltip background color has valid brightness',
             (FtGetTheme().GetTooltipBackground().R >= 0.0) and
             (FtGetTheme().GetTooltipBackground().R <= 1.0));
  AssertTrue('Tooltip text color has valid brightness',
             (FtGetTheme().GetTooltipTextColor().R >= 0.0) and
             (FtGetTheme().GetTooltipTextColor().R <= 1.0));
end;

procedure TFtDesktopWidgetsTest.TestTextWordWrapAndClipping();
var
  txt: TFtLabel;
  f: TFtFont;
  lines: TFtTextLineArray;
  sumChars: Integer;
  i: Integer;
  buf: array[0..99, 0..99] of TBgraPixel;
  canvas: TFtCanvasCPU;
  pBuf: PBgraPixel;
  x, y: Integer;
begin
  txt := TFtLabel.Create(nil, 'The quick brown fox jumps over the lazy dog');
  try
    // 1. Default properties
    AssertFalse('Default WordWrap is False', txt.WordWrap);
    AssertFalse('Default Wrap alias is False', txt.Wrap);

    // 2. Setting WordWrap / Wrap
    txt.WordWrap := True;
    AssertTrue('WordWrap is True', txt.WordWrap);
    AssertTrue('Wrap alias is True', txt.Wrap);

    txt.Wrap := False;
    AssertFalse('WordWrap after Wrap := False', txt.WordWrap);
    AssertFalse('Wrap alias after Wrap := False', txt.Wrap);

    txt.WordWrap := True;

    // 3. BuildLines with wide vs narrow width
    f := txt.Font;
    if not Assigned(f) then f := FtGetSystemFont();

    lines := txt.BuildLines(f, 2000.0);
    AssertEquals('Wide width yields 1 line', 1, Length(lines));
    AssertEquals('Single line text matches', 'The quick brown fox jumps over the lazy dog', lines[0].Text);

    lines := txt.BuildLines(f, 80.0);
    AssertTrue('Narrow width yields multiple lines', Length(lines) > 1);
    sumChars := 0;
    for i := 0 to High(lines) do
      Inc(sumChars, lines[i].CharLen);
    AssertEquals('All characters accounted for across lines', txt.CharCount(), sumChars);

    // 4. Long unbroken word
    txt.Text := 'Supercalifragilisticexpialidocious';
    lines := txt.BuildLines(f, 50.0);
    AssertTrue('Long unbroken word splits into multiple lines', Length(lines) > 1);
    sumChars := 0;
    for i := 0 to High(lines) do
      Inc(sumChars, lines[i].CharLen);
    AssertEquals('All characters of long word preserved', txt.CharCount(), sumChars);

    // 5. Explicit newlines
    txt.Text := 'Line 1'#10'Line 2'#10'Line 3';
    lines := txt.BuildLines(f, 500.0);
    AssertEquals('Explicit newlines yield 3 lines', 3, Length(lines));
    AssertEquals('Line 1 text', 'Line 1', lines[0].Text);
    AssertEquals('Line 2 text', 'Line 2', lines[1].Text);
    AssertEquals('Line 3 text', 'Line 3', lines[2].Text);

    // 6. Hit testing multiline text
    txt.X := 10;
    txt.Y := 10;
    txt.Width := 200;
    txt.Height := 100;
    lines := txt.BuildLines(f, 196.0);
    AssertTrue('Lines count >= 2', Length(lines) >= 2);
    AssertEquals('HitTestChar line 0 start', 0, txt.HitTestChar(12, Round(lines[0].Y)));
    AssertEquals('HitTestChar line 1 start', lines[1].StartChar, txt.HitTestChar(12, Round(lines[1].Y)));

    // 7. GetEffectiveHint on vertical overflow
    txt.Height := 20; // Only enough for 1 line, but text has 3 lines
    AssertEquals('Vertical overflow yields full text hint', 'Line 1'#10'Line 2'#10'Line 3', txt.GetEffectiveHint());
    txt.Height := 200; // Enough for all 3 lines
    AssertEquals('Sufficient height yields empty hint', '', txt.GetEffectiveHint());

    // 8. Clipping test: verify no text pixels drawn outside widget bounds
    pBuf := @buf[0, 0];
    for y := 0 to 99 do
      for x := 0 to 99 do
      begin
        buf[y, x].R := 255;
        buf[y, x].G := 255;
        buf[y, x].B := 255;
        buf[y, x].A := 255;
      end;

    canvas := TFtCanvasCPU.Create(pBuf, 100, 100);
    try
      txt.X := 10;
      txt.Y := 10;
      txt.Width := 40;
      txt.Height := 25;
      txt.Text := 'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW';
      txt.SetColor(0.0, 0.0, 0.0);
      txt.Draw(canvas);

      // Widget bound is X: [10..50], Y: [10..35].
      // Any pixel outside X > 50 or Y > 35 must remain untouched white (R=255)!
      for x := 52 to 99 do
        for y := 10 to 35 do
        begin
          AssertEquals('Pixel outside X bounds untouched', 255, buf[y, x].R);
        end;

      for y := 37 to 99 do
        for x := 10 to 50 do
        begin
          AssertEquals('Pixel outside Y bounds untouched', 255, buf[y, x].R);
        end;
    finally
      canvas.Free();
    end;
  finally
    txt.Free();
  end;
end;

var
  g_TestIconPainted: Boolean = False;
  g_TestButtonPainted: Boolean = False;
  g_TestIconX: Double = 0.0;
  g_TestIconY: Double = 0.0;
  g_TestIconW: Double = 0.0;
  g_TestIconH: Double = 0.0;

procedure TestButtonIconPainter(Sender: Pointer; Canvas: Pointer; X, Y, W, H: Double; State: cint32; UserData: Pointer); cdecl;
begin
  g_TestIconPainted := True;
  g_TestIconX := X;
  g_TestIconY := Y;
  g_TestIconW := W;
  g_TestIconH := H;
end;

procedure TestButtonOverlayPainter(Sender: Pointer; Canvas: Pointer; X, Y, W, H: Double; State: cint32; UserData: Pointer); cdecl;
begin
  g_TestButtonPainted := True;
end;

procedure TFtDesktopWidgetsTest.TestButtonIconAndCustomDrawing();
var
  btn: TFtButton;
  buf: array[0..99, 0..99] of TBgraPixel;
  canvas: TFtCanvasCPU;
  gw, gh: Integer;
begin
  btn := TFtButton.Create(nil);
  try
    btn.X := 10;
    btn.Y := 10;
    btn.Width := 120;
    btn.Height := 40;
    btn.Text := 'Save';

    // 1. Icon default state
    AssertNull('Initial icon is nil', btn.Icon);
    AssertEquals('Default icon position is ftbipLeft', Ord(ftbipLeft), Ord(btn.IconPosition));
    AssertEquals('Default icon gap is 6', 6, btn.IconGap);

    // 2. Load icon from SVG
    btn.LoadIconFromSVG('<svg width="16" height="16"><rect width="16" height="16" fill="#ff0000"/></svg>');
    AssertNotNull('Icon loaded from SVG', btn.Icon);
    AssertTrue('Icon width > 0', btn.Icon.Width > 0);
    AssertTrue('Icon height > 0', btn.Icon.Height > 0);

    // 3. Icon positioning & properties
    btn.IconPosition := ftbipRight;
    AssertEquals('Position right', Ord(ftbipRight), Ord(btn.IconPosition));
    btn.IconPosition := ftbipTop;
    AssertEquals('Position top', Ord(ftbipTop), Ord(btn.IconPosition));
    btn.IconPosition := ftbipOnly;
    AssertEquals('Position only', Ord(ftbipOnly), Ord(btn.IconPosition));
    btn.IconPosition := ftbipLeft;

    btn.IconWidth := 20;
    btn.IconHeight := 20;
    btn.IconGap := 10;
    AssertEquals('IconWidth is 20', 20, btn.IconWidth);
    AssertEquals('IconHeight is 20', 20, btn.IconHeight);
    AssertEquals('IconGap is 10', 10, btn.IconGap);

    btn.SetIconSize(24, 24);
    btn.GetIconSize(gw, gh);
    AssertEquals('GetIconSize width is 24', 24, gw);
    AssertEquals('GetIconSize height is 24', 24, gh);
    AssertEquals('Reloaded icon bitmap width is 24', 24, btn.Icon.Width);
    AssertEquals('Reloaded icon bitmap height is 24', 24, btn.Icon.Height);

    // 4. Rendering with icon
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 100, 100);
    try
      btn.Draw(canvas);
    finally
      canvas.Free();
    end;

    // 5. Custom icon paint callback
    g_TestIconPainted := False;
    g_TestButtonPainted := False;
    btn.OnPaintIcon := @TestButtonIconPainter;
    btn.OnPaint := @TestButtonOverlayPainter;

    canvas := TFtCanvasCPU.Create(@buf[0, 0], 100, 100);
    try
      btn.Draw(canvas);
      AssertTrue('Custom icon paint callback invoked', g_TestIconPainted);
      AssertTrue('Icon painted within button X bounds', (g_TestIconX >= btn.X) and (g_TestIconX + g_TestIconW <= btn.X + btn.Width));
      AssertTrue('Icon painted within button Y bounds', (g_TestIconY >= btn.Y) and (g_TestIconY + g_TestIconH <= btn.Y + btn.Height));
      AssertTrue('Custom overlay paint callback invoked', g_TestButtonPainted);
    finally
      canvas.Free();
    end;

    // 6. Clear icon
    btn.ClearIcon();
    AssertNull('Icon cleared', btn.Icon);

    // 7. Subpixel grid alignment: test that icon coordinates are always integer-snapped
    // regardless of whether caption width is odd or even, avoiding subpixel smearing.
    btn.OnPaint := nil;
    btn.IconWidth := 20;
    btn.IconHeight := 20;
    btn.IconGap := 8;

    btn.IconPosition := ftbipLeft;
    btn.Text := 'Backups';
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 100, 100);
    try
      g_TestIconX := -1.0;
      g_TestIconY := -1.0;
      btn.Draw(canvas);
      AssertEquals('Icon X must be integer for Backups', 0.0, Frac(g_TestIconX));
      AssertEquals('Icon Y must be integer for Backups', 0.0, Frac(g_TestIconY));
    finally
      canvas.Free();
    end;

    btn.Text := 'Celluloid';
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 100, 100);
    try
      g_TestIconX := -1.0;
      g_TestIconY := -1.0;
      btn.Draw(canvas);
      AssertEquals('Icon X must be integer for Celluloid', 0.0, Frac(g_TestIconX));
      AssertEquals('Icon Y must be integer for Celluloid', 0.0, Frac(g_TestIconY));
    finally
      canvas.Free();
    end;

    btn.IconPosition := ftbipRight;
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 100, 100);
    try
      g_TestIconX := -1.0;
      g_TestIconY := -1.0;
      btn.Draw(canvas);
      AssertEquals('Icon X must be integer for ftbipRight', 0.0, Frac(g_TestIconX));
      AssertEquals('Icon Y must be integer for ftbipRight', 0.0, Frac(g_TestIconY));
    finally
      canvas.Free();
    end;

    btn.IconPosition := ftbipTop;
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 100, 100);
    try
      g_TestIconX := -1.0;
      g_TestIconY := -1.0;
      btn.Draw(canvas);
      AssertEquals('Icon X must be integer for ftbipTop', 0.0, Frac(g_TestIconX));
      AssertEquals('Icon Y must be integer for ftbipTop', 0.0, Frac(g_TestIconY));
    finally
      canvas.Free();
    end;

    btn.IconPosition := ftbipOnly;
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 100, 100);
    try
      g_TestIconX := -1.0;
      g_TestIconY := -1.0;
      btn.Draw(canvas);
      AssertEquals('Icon X must be integer for ftbipOnly', 0.0, Frac(g_TestIconX));
      AssertEquals('Icon Y must be integer for ftbipOnly', 0.0, Frac(g_TestIconY));
    finally
      canvas.Free();
    end;

    // 8. Flat button behavior
    AssertFalse('Default button is not flat', btn.Flat);
    btn.Flat := True;
    AssertTrue('Button is flat after assignment', btn.Flat);

    canvas := TFtCanvasCPU.Create(@buf[0, 0], 100, 100);
    try
      // Normal state flat draw (no exception, draws cleanly without plate/border)
      btn.Draw(canvas);
      // Hovered state flat draw (draws hover highlight)
      btn.MouseEnter();
      btn.Draw(canvas);
      btn.MouseLeave();
    finally
      canvas.Free();
    end;
    btn.Flat := False;
    AssertFalse('Button Flat can be reset to False', btn.Flat);
  finally
    btn.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestButtonTextOverflowAndEllipsis();
var
  fnt: TFtFont;
  orig, fitted: string;
  w: Double;
  btn: TFtButton;
  buf: array[0..99, 0..199] of TBgraPixel;
  canvas: TFtCanvasCPU;
  px: Integer;
begin
  fnt := FtGetSystemFont();
  orig := 'Super Long Button Caption That Exceeds Width';
  w := fnt.GetTextWidth(orig);
  AssertTrue('Original text width > 100', w > 100.0);

  // 1. Text fits within large width
  fitted := FtFitTextWithEllipsis(orig, fnt, w + 50.0);
  AssertEquals('Text fits untouched', orig, fitted);

  // 2. Text ellipsized when width is constrained
  fitted := FtFitTextWithEllipsis(orig, fnt, 100.0);
  AssertTrue('Ellipsis added', Pos('…', fitted) > 0);
  AssertTrue('Fitted width within limit', fnt.GetTextWidth(fitted) <= 100.0);

  // 3. Narrow limit
  fitted := FtFitTextWithEllipsis(orig, fnt, 10.0);
  AssertTrue('Narrow limit <= 10.0', fnt.GetTextWidth(fitted) <= 10.0);

  // 4. Drawing containment: verify no text pixels bleed outside button bounds
  FillChar(buf, SizeOf(buf), 0);
  canvas := TFtCanvasCPU.Create(@buf[0, 0], 200, 100);
  try
    btn := TFtButton.Create(nil);
    try
      btn.X := 20;
      btn.Y := 20;
      btn.Width := 50;
      btn.Height := 30;
      btn.Text := orig;
      btn.Draw(canvas);

      // Button ends at X = 70. Pixels at X >= 75 along text baseline (Y = 30..40) must be 0
      for px := 75 to 190 do
      begin
        AssertEquals('No text bleed at X=' + IntToStr(px) + ', Y=35', 0, buf[35, px].A);
      end;

      // Also verify with icon
      FillChar(buf, SizeOf(buf), 0);
      btn.SetIconBitmap(TFloriaImage.Create(16, 16, fpfBGRA32), True);
      btn.IconWidth := 16;
      btn.IconHeight := 16;
      btn.IconGap := 6;
      btn.Draw(canvas);
      for px := 75 to 190 do
      begin
        AssertEquals('No text bleed with icon at X=' + IntToStr(px) + ', Y=35', 0, buf[35, px].A);
      end;
    finally
      btn.Free();
    end;
  finally
    canvas.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestButtonAlignment();
var
  btn: TFtButton;
  sheet: TFtStyleSheet;
  st: TFtWidgetStyle;
begin
  btn := TFtButton.Create(nil);
  try
    btn.X := 0; btn.Y := 0; btn.Width := 200; btn.Height := 36;
    btn.Text := 'Panel Task';

    // 1. Default alignment is fttaCenter
    AssertEquals('Default button alignment is fttaCenter', Ord(fttaCenter), Ord(btn.Alignment));
    AssertEquals('Default effective alignment is fttaCenter', Ord(fttaCenter), Ord(btn.GetEffectiveAlignment()));

    // 2. Explicit alignment setting
    btn.Alignment := fttaLeft;
    AssertEquals('Explicit alignment fttaLeft', Ord(fttaLeft), Ord(btn.Alignment));
    AssertEquals('Effective alignment fttaLeft', Ord(fttaLeft), Ord(btn.GetEffectiveAlignment()));

    btn.Alignment := fttaRight;
    AssertEquals('Explicit alignment fttaRight', Ord(fttaRight), Ord(btn.Alignment));
    AssertEquals('Effective alignment fttaRight', Ord(fttaRight), Ord(btn.GetEffectiveAlignment()));

    btn.Alignment := fttaCenter;
    AssertEquals('Explicit alignment fttaCenter', Ord(fttaCenter), Ord(btn.Alignment));

    // 3. CSS text-align support
    sheet := TFtStyleSheet.Create();
    try
      sheet.LoadFromString('button.left-btn { text-align: left; }' + LineEnding +
                           'button.right-btn { text-align: right; }');
      st := sheet.ResolveStyle('button', '', 'left-btn', '');
      AssertTrue('CSS style has text-align', st.HasTextAlign);
      AssertEquals('CSS text-align is left', 'left', st.TextAlign);

      st := sheet.ResolveStyle('button', '', 'right-btn', '');
      AssertTrue('CSS style has text-align right', st.HasTextAlign);
      AssertEquals('CSS text-align is right', 'right', st.TextAlign);
    finally
      sheet.Free();
    end;
  finally
    btn.Free();
  end;
end;

var
  g_TestPathBarNavigated: Boolean = False;
  g_TestPathBarNavPath: string = '';
  g_TestPathBarModeChanged: Boolean = False;
  g_TestPathBarNewMode: cint32 = -1;

procedure TestPathBarNavigateCallback(Sender: Pointer; const APath: PChar; UserData: Pointer); cdecl;
begin
  g_TestPathBarNavigated := True;
  if Assigned(APath) then
    g_TestPathBarNavPath := StrPas(APath)
  else
    g_TestPathBarNavPath := '';
end;

procedure TestPathBarModeChangeCallback(Sender: Pointer; AMode: cint32; UserData: Pointer); cdecl;
begin
  g_TestPathBarModeChanged := True;
  g_TestPathBarNewMode := AMode;
end;

procedure TFtDesktopWidgetsTest.TestPathBar();
var
  pb: TFtPathBar;
  canvas: TFtCanvasCPU;
  buf: array[0..39, 0..399] of TBgraPixel;
  cursorType: Integer;
begin
  g_TestPathBarNavigated := False;
  g_TestPathBarNavPath := '';
  g_TestPathBarModeChanged := False;
  g_TestPathBarNewMode := -1;

  pb := TFtPathBar.Create(nil, '/home/afumi/Documents/projects');
  try
    pb.X := 10;
    pb.Y := 10;
    pb.Width := 400;
    pb.Height := 36;
    pb.OnNavigate := @TestPathBarNavigateCallback;
    pb.OnModeChange := @TestPathBarModeChangeCallback;

    // 1. Initial State & Defaults
    AssertEquals('Initial mode is ftpbmBreadcrumbs', Ord(ftpbmBreadcrumbs), Ord(pb.Mode));
    AssertEquals('Initial path', '/home/afumi/Documents/projects', pb.Path);
    AssertNotNull('Internal entry exists', pb.Input);
    AssertFalse('Entry hidden in breadcrumbs mode', pb.Input.Visible);
    AssertEquals('Entry text matches path', '/home/afumi/Documents/projects', pb.Input.Text);
    AssertEquals('PathBar CornerRadius matches entry (5.0)', 5.0, pb.CornerRadius);
    AssertEquals('Unfocused PathBar pseudo-class is empty', '', pb.GetStatePseudoClass());

    // 2. Render in Breadcrumbs Mode
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 400, 40);
    try
      pb.Draw(canvas);
    finally
      canvas.Free();
    end;

    // 3. Cursor in Breadcrumbs Mode: empty area should be FT_CURSOR_IBEAM
    cursorType := pb.GetCursor();
    AssertEquals('Empty area cursor is I-Beam', FT_CURSOR_IBEAM, cursorType);

    // 4. Mode Switching to Edit Mode
    pb.Mode := ftpbmEdit;
    AssertEquals('Mode is ftpbmEdit', Ord(ftpbmEdit), Ord(pb.Mode));
    AssertTrue('Entry visible in edit mode', pb.Input.Visible);
    AssertTrue('Mode change callback triggered', g_TestPathBarModeChanged);
    AssertEquals('New mode in callback', Ord(ftpbmEdit), g_TestPathBarNewMode);
    AssertEquals('Edit mode PathBar pseudo-class is :focus', ':focus', pb.GetStatePseudoClass());
    AssertTrue('Edit mode IsFocusedForDrawing is true', pb.IsFocusedForDrawing());

    // 5. Render in Edit Mode
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 400, 40);
    try
      pb.Draw(canvas);
    finally
      canvas.Free();
    end;

    // 6. Inline editing and CommitEdit
    pb.Input.Text := '/var/log/syslog';
    pb.CommitEdit();
    AssertEquals('Mode returned to ftpbmBreadcrumbs', Ord(ftpbmBreadcrumbs), Ord(pb.Mode));
    AssertFalse('Entry hidden again', pb.Input.Visible);
    AssertEquals('Path updated to committed text', '/var/log/syslog', pb.Path);
    AssertTrue('OnNavigate called on commit', g_TestPathBarNavigated);
    AssertEquals('Navigated path', '/var/log/syslog', g_TestPathBarNavPath);

    // 7. CancelEdit
    pb.Mode := ftpbmEdit;
    pb.Input.Text := '/tmp/unsaved';
    pb.CancelEdit();
    AssertEquals('Mode returned to ftpbmBreadcrumbs after cancel', Ord(ftpbmBreadcrumbs), Ord(pb.Mode));
    AssertEquals('Path preserved unchanged on cancel', '/var/log/syslog', pb.Path);
    AssertEquals('Entry text reverted to path', '/var/log/syslog', pb.Input.Text);

    // 8. Direct Navigation
    g_TestPathBarNavigated := False;
    pb.NavigateTo('/home/afumi');
    AssertEquals('Path updated by NavigateTo', '/home/afumi', pb.Path);
    AssertTrue('OnNavigate called by NavigateTo', g_TestPathBarNavigated);
    AssertEquals('Navigated to /home/afumi', '/home/afumi', g_TestPathBarNavPath);

    // 9. Root Display Name customization
    pb.RootDisplayName := 'Filesystem';
    AssertEquals('RootDisplayName updated', 'Filesystem', pb.RootDisplayName);

    // 10. Mouse click on empty space switches to edit mode
    pb.Mode := ftpbmBreadcrumbs;
    // MouseDown at empty space (e.g. x = 380, y = 20 is past segments)
    pb.MouseDown(350, 20, 1);
    AssertEquals('Clicking empty area switches to edit mode', Ord(ftpbmEdit), Ord(pb.Mode));
    AssertTrue('Entry visible after empty space click', pb.Input.Visible);

    // 11. Tab Auto-Completion
    if DirectoryExists('/usr/bin') then
    begin
      pb.Input.Text := '/usr/bi';
      pb.Input.KeyDown($FF09, 0, '');
      AssertEquals('Tab auto-completes /usr/bi to /usr/bin/', '/usr/bin/', pb.Input.Text);
    end;
  finally
    pb.Free();
  end;
end;

var
  g_TestUrlSubmitted: Boolean = False;
  g_TestUrlSubmitValue: string = '';
  g_TestUrlSecurityClicked: Boolean = False;
  g_TestUrlSecurityValue: cint32 = -1;
  g_TestUrlBookmarkClicked: Boolean = False;
  g_TestUrlBookmarkValue: cint32 = -1;

procedure TestUrlEntrySubmitCallback(Sender: Pointer; const AUrl: PChar; UserData: Pointer); cdecl;
begin
  g_TestUrlSubmitted := True;
  if Assigned(AUrl) then
    g_TestUrlSubmitValue := StrPas(AUrl)
  else
    g_TestUrlSubmitValue := '';
end;

procedure TestUrlEntrySecurityClickCallback(Sender: Pointer; ASecurityState: cint32; UserData: Pointer); cdecl;
begin
  g_TestUrlSecurityClicked := True;
  g_TestUrlSecurityValue := ASecurityState;
end;

procedure TestUrlEntryBookmarkClickCallback(Sender: Pointer; ABookmarked: cint32; UserData: Pointer); cdecl;
begin
  g_TestUrlBookmarkClicked := True;
  g_TestUrlBookmarkValue := ABookmarked;
end;

procedure TFtDesktopWidgetsTest.TestUrlEntry();
var
  ue: TFtUrlBar;
  canvas: TFtCanvasCPU;
  buf: array[0..39, 0..499] of TBgraPixel;
  cursorType: Integer;
begin
  g_TestUrlSubmitted := False;
  g_TestUrlSubmitValue := '';
  g_TestUrlSecurityClicked := False;
  g_TestUrlSecurityValue := -1;
  g_TestUrlBookmarkClicked := False;
  g_TestUrlBookmarkValue := -1;

  ue := TFtUrlBar.Create(nil, 'https://github.com/floria/floria-toolkit');
  try
    ue.X := 10;
    ue.Y := 10;
    ue.Width := 500;
    ue.Height := 36;
    ue.OnSubmit := @TestUrlEntrySubmitCallback;
    ue.OnSecurityClick := @TestUrlEntrySecurityClickCallback;
    ue.OnBookmarkClick := @TestUrlEntryBookmarkClickCallback;

    // 1. Initial State & Defaults
    AssertEquals('Initial URL', 'https://github.com/floria/floria-toolkit', ue.Url);
    AssertEquals('Security state is ftussSecure', Ord(ftussSecure), Ord(ue.SecurityState));
    AssertFalse('Default not bookmarked', ue.Bookmarked);
    AssertTrue('ShowSecurityChip default True', ue.ShowSecurityChip);
    AssertTrue('ShowBookmarkButton default True', ue.ShowBookmarkButton);
    AssertTrue('AutoPrefixHttps default True', ue.AutoPrefixHttps);
    AssertFalse('Default not editing', ue.IsEditing);
    AssertNotNull('Internal SubEntry exists', ue.Input);
    AssertFalse('SubEntry hidden initially', ue.Input.Visible);
    AssertEquals('CornerRadius is 18.0 (pill)', 18.0, ue.CornerRadius);
    AssertEquals('Unfocused UrlEntry pseudo-class is empty', '', ue.GetStatePseudoClass());

    // 2. Render in Display Mode (Domain Contrast)
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 500, 40);
    try
      ue.Draw(canvas);
    finally
      canvas.Free();
    end;

    // 3. Cursor over URL area is FT_CURSOR_IBEAM
    cursorType := ue.GetCursor();
    AssertEquals('URL area cursor is I-Beam', FT_CURSOR_IBEAM, cursorType);

    // 4. Enter edit mode
    ue.IsEditing := True;
    AssertTrue('IsEditing is True', ue.IsEditing);
    AssertTrue('SubEntry is visible in edit mode', ue.Input.Visible);
    AssertEquals('SubEntry text matches URL', 'https://github.com/floria/floria-toolkit', ue.Input.Text);
    AssertEquals('Edit mode UrlEntry pseudo-class is :focus', ':focus', ue.GetStatePseudoClass());
    AssertTrue('Edit mode IsFocusedForDrawing is true', ue.IsFocusedForDrawing());

    // 5. Render in Edit Mode
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 500, 40);
    try
      ue.Draw(canvas);
    finally
      canvas.Free();
    end;

    // 6. Adaptive pill shape on height change
    ue.Height := 44;
    AssertEquals('CornerRadius adapts to 22.0 pill for 44px height', 22.0, ue.CornerRadius);
    ue.Height := 36;
    AssertEquals('CornerRadius reverts to 18.0 pill for 36px height', 18.0, ue.CornerRadius);

    // 7. Commit edit with AutoPrefixHttps
    ue.Input.Text := 'gitlab.com/projects';
    ue.CommitEdit();
    AssertFalse('IsEditing returned to False after commit', ue.IsEditing);
    AssertEquals('UrlEntry pseudo-class reverts to empty after commit', '', ue.GetStatePseudoClass());
    AssertFalse('SubEntry hidden after commit', ue.Input.Visible);
    AssertEquals('AutoPrefix applied https://', 'https://gitlab.com/projects', ue.Url);
    AssertTrue('OnSubmit callback triggered', g_TestUrlSubmitted);
    AssertEquals('Submitted URL', 'https://gitlab.com/projects', g_TestUrlSubmitValue);

    // 7. Cancel edit restores previous URL
    ue.IsEditing := True;
    ue.Input.Text := 'discarded-typing';
    ue.CancelEdit();
    AssertFalse('IsEditing False after cancel', ue.IsEditing);
    AssertEquals('URL restored after cancel', 'https://gitlab.com/projects', ue.Url);

    // 8. Protocol parsing and security states
    ue.Url := 'http://insecure.site';
    AssertEquals('Insecure protocol detected', Ord(ftussInsecure), Ord(ue.SecurityState));

    ue.Url := 'file:///home/afumi/test.txt';
    AssertEquals('File protocol detected', Ord(ftussFile), Ord(ue.SecurityState));

    ue.Url := 'floria://settings';
    AssertEquals('Internal protocol detected', Ord(ftussInternal), Ord(ue.SecurityState));

    // 9. Bookmark toggling
    ue.Bookmarked := True;
    AssertTrue('Bookmarked is True', ue.Bookmarked);

    // 10. Click on text area switches to editing
    ue.IsEditing := False;
    ue.MouseDown(200, 20, 1);
    AssertTrue('Clicking text area switches to edit mode', ue.IsEditing);
    AssertTrue('SubEntry visible after click', ue.Input.Visible);
  finally
    ue.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestEntryCursorPositionAndSetTextPreservation();
var
  entry: TFtTextInput;
begin
  entry := TFtTextInput.Create(nil);
  try
    entry.Text := 'hello world';
    AssertEquals('Initial cursor at end', 11, entry.CursorPos);

    // Set cursor to position 5
    entry.CursorPos := 5;
    AssertEquals('Cursor positioned at 5', 5, entry.CursorPos);

    // Re-assign identical text - cursor must not jump to the end
    entry.Text := 'hello world';
    AssertEquals('Cursor preserved at 5 after re-assigning identical text', 5, entry.CursorPos);

    // Type a character at position 5
    entry.InsertText('X');
    AssertEquals('Text updated with inserted char', 'helloX world', entry.Text);
    AssertEquals('Cursor advanced to 6 after insert', 6, entry.CursorPos);

    // Re-assigning the updated text must still preserve cursor at 6
    entry.Text := 'helloX world';
    AssertEquals('Cursor preserved at 6 after re-assigning updated text', 6, entry.CursorPos);

    // Changing text to different value resets cursor to end of new text
    entry.Text := 'new text';
    AssertEquals('Cursor moved to end of newly set text', 8, entry.CursorPos);
  finally
    entry.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestFrostedGlassBackdropBlurInvalidation();
var
  win: TFtWindow;
  cont: TFtContainer;
  btn: TFtButton;
  cont2: TFtContainer;
  btn2: TFtButton;
begin
  win := TFtWindow.Create(800, 600, 'TestBlurWin');
  try
    win.Visible := True;

    // 1. Container with FBackdropBlur property
    cont := TFtContainer.Create(win);
    cont.X := 50;
    cont.Y := 100;
    cont.Width := 400;
    cont.Height := 300;
    cont.BackdropBlur := 20.0;
    cont.Visible := True;

    AssertTrue('Container HasBackdropBlur with property', cont.HasBackdropBlur());

    btn := TFtButton.Create(cont);
    btn.X := 80;
    btn.Y := 120;
    btn.Width := 100;
    btn.Height := 30;
    btn.Visible := True;

    // Reset window dirty tracking
    win.HasDirtyRect := False;
    win.FullRepaint := False;
    win.NeedsRepaint := False;

    // Child button invalidates
    btn.Invalidate();

    AssertTrue('Window has dirty rect after child button invalidate', win.HasDirtyRect);
    // Verify dirty rect encompasses the entire container bounds
    AssertTrue('DirtyLeft covers container', win.DirtyLeft <= cont.X - 4);
    AssertTrue('DirtyTop covers container', win.DirtyTop <= cont.Y - 4);
    AssertTrue('DirtyRight covers container', win.DirtyRight >= cont.X + cont.Width + 4);
    AssertTrue('DirtyBottom covers container', win.DirtyBottom >= cont.Y + cont.Height + 4);

    // 2. Container with CSS backdrop-filter: blur(...)
    cont2 := TFtContainer.Create(win);
    cont2.X := 500;
    cont2.Y := 50;
    cont2.Width := 250;
    cont2.Height := 200;
    cont2.InlineStyle := 'backdrop-filter: blur(15px);';
    cont2.Visible := True;

    AssertTrue('Container HasBackdropBlur with CSS style', cont2.HasBackdropBlur());

    btn2 := TFtButton.Create(cont2);
    btn2.X := 520;
    btn2.Y := 70;
    btn2.Width := 80;
    btn2.Height := 30;
    btn2.Visible := True;

    // Reset window dirty tracking
    win.HasDirtyRect := False;
    win.FullRepaint := False;
    win.NeedsRepaint := False;

    // Child button invalidates
    btn2.Invalidate();

    AssertTrue('Window has dirty rect after cont2 child button invalidate', win.HasDirtyRect);
    AssertTrue('DirtyLeft covers cont2', win.DirtyLeft <= cont2.X - 4);
    AssertTrue('DirtyTop covers cont2', win.DirtyTop <= cont2.Y - 4);
    AssertTrue('DirtyRight covers cont2', win.DirtyRight >= cont2.X + cont2.Width + 4);
    AssertTrue('DirtyBottom covers cont2', win.DirtyBottom >= cont2.Y + cont2.Height + 4);

    // 3. Ultra-fast sub-rectangle invalidation when cache is valid
    // Simulate initial container draw which captures the cache
    cont.Draw(win.Canvas);
    AssertTrue('Container cache valid after drawing', cont.IsBackdropCacheValid());

    // Reset window dirty tracking
    win.HasDirtyRect := False;
    win.FullRepaint := False;
    win.NeedsRepaint := False;

    // Child button invalidates with valid cache
    btn.Invalidate();

    AssertTrue('Window has dirty rect after cached child button invalidate', win.HasDirtyRect);
    // Verify dirty rect is localized ONLY to button bounds and NOT expanded to full container!
    AssertEquals('DirtyLeft localized to button', btn.X - 4, win.DirtyLeft);
    AssertEquals('DirtyTop localized to button', btn.Y - 4, win.DirtyTop);
    AssertEquals('DirtyRight localized to button', btn.X + btn.Width + 4, win.DirtyRight);
    AssertEquals('DirtyBottom localized to button', btn.Y + btn.Height + 4, win.DirtyBottom);

    // 4. Outside invalidation intersecting container invalidates cache and expands
    win.HasDirtyRect := False;
    win.FullRepaint := False;
    win.NeedsRepaint := False;

    // Invalidate across container boundary (from Y=40 to Y=150, intersecting cont at Y=100)
    win.InvalidateRect(40, 40, 200, 110);

    AssertFalse('Cache invalidated when outside rect intersects container', cont.IsBackdropCacheValid());
    AssertTrue('DirtyLeft expanded to container', win.DirtyLeft <= cont.X - 4);
    AssertTrue('DirtyBottom expanded to container', win.DirtyBottom >= cont.Y + cont.Height + 4);
  finally
    win.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestContainerVsPanelDefaults();
var
  cont: TFtContainer;
  pan: TFtPanel;
  ent: TFtTextInput;
  ta: TFtTextArea;
  tbl: TFtTable;
  tv: TFtTreeView;
begin
  // 1. Native Pascal TFtContainer: transparent by default
  cont := TFtContainer.Create(nil);
  try
    AssertFalse('TFtContainer DrawFrame default is False', cont.DrawFrame);
    AssertFalse('TFtContainer DrawFocusRing default is False', cont.DrawFocusRing);
    AssertEquals('TFtContainer PaddingX is 0', 0.0, cont.PaddingX, 0.001);
    AssertEquals('TFtContainer PaddingY is 0', 0.0, cont.PaddingY, 0.001);
    AssertEquals('TFtContainer CornerRadius is 0', 0.0, cont.CornerRadius, 0.001);
    AssertEquals('TFtContainer element type', 'container', cont.GetElementType());
    AssertFalse('TFtContainer does not receive theme bg', cont.GetResolvedStyle().HasBgColor);
    AssertFalse('TFtContainer does not receive theme border', cont.GetResolvedStyle().HasBorderColor);
  finally
    cont.Free();
  end;

  // 2. Native Pascal TFtPanel: styled frame plate by default
  pan := TFtPanel.Create(nil);
  try
    AssertTrue('TFtPanel is TFtContainer', pan is TFtContainer);
    AssertTrue('TFtPanel DrawFrame default is True', pan.DrawFrame);
    AssertTrue('TFtPanel DrawFocusRing default is True', pan.DrawFocusRing);
    AssertEquals('TFtPanel PaddingX is 8.0', 8.0, pan.PaddingX, 0.001);
    AssertEquals('TFtPanel PaddingY is 6.0', 6.0, pan.PaddingY, 0.001);
    AssertEquals('TFtPanel element type', 'panel', pan.GetElementType());
    AssertTrue('TFtPanel receives theme bg', pan.GetResolvedStyle().HasBgColor);
    AssertTrue('TFtPanel receives theme border', pan.GetResolvedStyle().HasBorderColor);
    AssertTrue('TFtPanel has rounded corners (> 0)', pan.CornerRadius > 0.0);
  finally
    pan.Free();
  end;

  // 3. TFtTextInput: rounded corners via theme CSS (5.0)
  ent := TFtTextInput.Create(nil);
  try
    AssertTrue('TFtTextInput is TFtContainer', ent is TFtContainer);
    AssertTrue('TFtTextInput DrawFrame default is True', ent.DrawFrame);
    AssertEquals('TFtTextInput CornerRadius resolves to CSS border-radius', 5.0, ent.CornerRadius, 0.001);

    // Explicit override
    ent.CornerRadius := 0.0;
    AssertEquals('TFtTextInput CornerRadius explicit 0 override', 0.0, ent.CornerRadius, 0.001);
    ent.CornerRadius := 10.0;
    AssertEquals('TFtTextInput CornerRadius explicit override', 10.0, ent.CornerRadius, 0.001);
  finally
    ent.Free();
  end;

  // 4. TFtTextArea: rounded corners via theme CSS (5.0)
  ta := TFtTextArea.Create(nil);
  try
    AssertTrue('TFtTextArea is TFtContainer', ta is TFtContainer);
    AssertTrue('TFtTextArea DrawFrame default is True', ta.DrawFrame);
    AssertEquals('TFtTextArea CornerRadius resolves to CSS border-radius', 5.0, ta.CornerRadius, 0.001);
  finally
    ta.Free();
  end;

  // 5. TFtTable and TFtTreeView: rounded corners via theme default
  tbl := TFtTable.Create(nil);
  try
    AssertTrue('TFtTable is TFtContainer', tbl is TFtContainer);
    AssertTrue('TFtTable DrawFrame default is True', tbl.DrawFrame);
    AssertTrue('TFtTable CornerRadius resolves to theme default (> 0)', tbl.CornerRadius > 0.0);
  finally
    tbl.Free();
  end;

  tv := TFtTreeView.Create(nil);
  try
    AssertTrue('TFtTreeView is TFtContainer', tv is TFtContainer);
    AssertTrue('TFtTreeView DrawFrame default is True', tv.DrawFrame);
    AssertTrue('TFtTreeView CornerRadius resolves to theme default (> 0)', tv.CornerRadius > 0.0);
  finally
    tv.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestWidgetVisibilityAndShowing();
var
  win: TFtWindow;
  box: TFtContainer;
  child1, child2: TFtButton;
begin
  win := TFtWindow.Create(800, 600, 'TestVisWin');
  try
    // Windows start hidden (Visible = False)
    AssertFalse('Window starts hidden', win.Visible);
    AssertFalse('Window is not showing', win.IsShowing());
    AssertFalse('Window Showing property is False', win.Showing);

    box := TFtContainer.Create(win);
    child1 := TFtButton.Create(box);
    child2 := TFtButton.Create(box);

    // Regular widgets start visible
    AssertTrue('Box starts visible', box.Visible);
    AssertTrue('Child1 starts visible', child1.Visible);
    AssertTrue('Child2 starts visible', child2.Visible);

    // But because the window is hidden, IsShowing is False
    AssertFalse('Box is not showing because window is hidden', box.IsShowing());
    AssertFalse('Child1 is not showing because window is hidden', child1.IsShowing());

    // When window is shown
    win.Visible := True;
    AssertTrue('Window is visible', win.Visible);
    AssertTrue('Window is showing', win.IsShowing());
    AssertTrue('Box is showing', box.IsShowing());
    AssertTrue('Child1 is showing', child1.IsShowing());
    AssertTrue('Child2 is showing', child2.IsShowing());

    // Hide intermediate container
    box.Visible := False;
    AssertFalse('Box is not visible', box.Visible);
    AssertFalse('Box is not showing', box.IsShowing());
    // Child1 has Visible = True, but Showing = False because parent box is hidden!
    AssertTrue('Child1 explicit Visible is still True', child1.Visible);
    AssertFalse('Child1 Showing is False because parent is hidden', child1.IsShowing());
    AssertFalse('Child1 Showing property is False', child1.Showing);

    // Re-show container, hide child2
    box.Visible := True;
    child2.Visible := False;
    AssertTrue('Child1 is showing again', child1.IsShowing());
    AssertFalse('Child2 is not visible', child2.Visible);
    AssertFalse('Child2 is not showing', child2.IsShowing());
  finally
    win.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestIconViewLayoutAndItems();
var
  iv: TFtIconView;
  rx, ry, rw, rh: Double;
  idx: Integer;
begin
  iv := TFtIconView.Create(nil);
  try
    AssertEquals('ScrollBarMode defaults to vertical only', Ord(ftsbmVerticalOnly), Ord(iv.ScrollBarMode));
    iv.SetBounds(0, 0, 400, 300);
    AssertFalse('Horizontal scrollbar not visible initially', Assigned(iv.HScrollBar) and iv.HScrollBar.Visible);

    iv.AddItem('File1.txt');
    iv.AddItem('File2.png');
    iv.AddItem('File3.pdf');
    iv.AddItem('Folder1');
    iv.AddItem('Folder2');

    AssertEquals('Item count is 5', 5, iv.ItemCount);
    AssertFalse('Horizontal scrollbar not visible with items', Assigned(iv.HScrollBar) and iv.HScrollBar.Visible);
    AssertEquals('Item 0 caption', 'File1.txt', iv.Items[0].Text);
    AssertEquals('Item 3 caption', 'Folder1', iv.Items[3].Text);

    // Default zoom is ftizNormal: ItemWidth=96, SpacingX=8, PaddingX=8
    // Width=400, availW = 400 - 16 = 384
    // Columns = (384 + 8) / (96 + 8) = 392 / 104 = 3
    AssertEquals('Columns computed as 3', 3, iv.Columns);

    // 5 items in 3 columns = 2 rows
    // Height = 16 + (2 * 104) + 8 = 232
    AssertEquals('ContentHeight is 232', 232.0, iv.ContentHeight);

    // Item 0 is at (0, 0): X = 8, Y = 8
    AssertTrue('Item 0 rect ok', iv.GetItemRect(0, rx, ry, rw, rh));
    AssertEquals('Item 0 X is 8', 8.0, rx);
    AssertEquals('Item 0 Y is 8', 8.0, ry);
    AssertEquals('Item 0 W is 96', 96.0, rw);
    AssertEquals('Item 0 H is 104', 104.0, rh);

    // Item 3 is at (0, 1): X = 8, Y = 8 + 104 + 8 = 120
    AssertTrue('Item 3 rect ok', iv.GetItemRect(3, rx, ry, rw, rh));
    AssertEquals('Item 3 X is 8', 8.0, rx);
    AssertEquals('Item 3 Y is 120', 120.0, ry);

    // Hit testing
    idx := iv.ItemAtPosition(15, 15);
    AssertEquals('Hit at (15, 15) is item 0', 0, idx);

    idx := iv.ItemAtPosition(15, 125);
    AssertEquals('Hit at (15, 125) is item 3', 3, idx);

    // Subtext
    iv.Items[0].SubText := '1.2 MB';
    AssertEquals('Item 0 subtext is set', '1.2 MB', iv.Items[0].SubText);

    // Zoom level change
    iv.ZoomLevel := ftizSmall;
    AssertEquals('Icon size for small is 32', 32, iv.IconSize);
    AssertEquals('Item width for small is 80', 80.0, iv.ItemWidth);

    // Delete item
    iv.DeleteItem(0);
    AssertEquals('Item count after delete is 4', 4, iv.ItemCount);
    AssertEquals('New item 0 is File2.png', 'File2.png', iv.Items[0].Text);

    // Clear
    iv.Clear();
    AssertEquals('Item count after clear is 0', 0, iv.ItemCount);
    AssertFalse('Horizontal scrollbar not visible after clear', Assigned(iv.HScrollBar) and iv.HScrollBar.Visible);
  finally
    iv.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestIconViewSelectionAndMarquee();
var
  iv: TFtIconView;
  arr: TIntegerDynArray;
begin
  iv := TFtIconView.Create(nil);
  try
    iv.X := 0;
    iv.Y := 0;
    iv.Width := 400;
    iv.Height := 300;

    iv.AddItem('Item0');
    iv.AddItem('Item1');
    iv.AddItem('Item2');
    iv.AddItem('Item3');
    iv.AddItem('Item4');
    iv.AddItem('Item5');

    // Single selection
    iv.SelectedIndex := 2;
    AssertEquals('Selected index is 2', 2, iv.SelectedIndex);
    AssertTrue('Item 2 is selected', iv.IsItemSelected(2));
    AssertFalse('Item 0 is not selected', iv.IsItemSelected(0));

    // Keyboard navigation Down (columns=3): from 2 moves to 5
    iv.KeyDown($FF54, 0, '');
    AssertEquals('KeyDown Down moved to index 5', 5, iv.SelectedIndex);

    // Keyboard navigation Left: from 5 moves to 4
    iv.KeyDown($FF51, 0, '');
    AssertEquals('KeyDown Left moved to index 4', 4, iv.SelectedIndex);

    // Keyboard navigation Up: from 4 moves to 1
    iv.KeyDown($FF52, 0, '');
    AssertEquals('KeyDown Up moved to index 1', 1, iv.SelectedIndex);

    // Keyboard navigation Right: from 1 moves to 2
    iv.KeyDown($FF53, 0, '');
    AssertEquals('KeyDown Right moved to index 2', 2, iv.SelectedIndex);

    // Multi-selection
    iv.MultiSelect := True;
    iv.SelectAll();
    AssertEquals('SelectAll selected 6 items', 6, iv.GetSelectedCount());

    arr := iv.GetSelectedIndices();
    AssertEquals('Selected indices length is 6', 6, Length(arr));

    iv.ClearSelection();
    AssertEquals('ClearSelection cleared all items', 0, iv.GetSelectedCount());

    // Marquee selection simulation: drag over items 0 and 1 in row 0 (Y: 8..112)
    // Row 1 starts at Y: 120
    iv.MouseDown(0, 0, 1);
    iv.MouseMove(210, 100);
    iv.MouseUp(210, 100, 1);

    AssertTrue('Item 0 selected by marquee', iv.IsItemSelected(0));
    AssertTrue('Item 1 selected by marquee', iv.IsItemSelected(1));
    AssertFalse('Item 3 not selected by marquee', iv.IsItemSelected(3));

    // Space toggles selection of current focused item
    iv.SelectedIndex := 1;
    AssertTrue('Item 1 is selected', iv.IsItemSelected(1));
    iv.KeyDown($0020, 0, ' ');
    AssertFalse('Item 1 toggled off by Space', iv.IsItemSelected(1));
    iv.KeyDown($0020, 0, ' ');
    AssertTrue('Item 1 toggled on by Space', iv.IsItemSelected(1));

    // Ctrl+Navigation moves focus without altering selection
    FtSetKeyboardModifiers(FT_KEY_MOD_CONTROL);
    iv.KeyDown($FF53, FT_KEY_MOD_CONTROL, '');
    AssertEquals('Focus moved right to item 2', 2, iv.SelectedIndex);
    AssertFalse('Item 2 not selected yet', iv.IsItemSelected(2));
    AssertTrue('Item 1 remains selected', iv.IsItemSelected(1));
    FtSetKeyboardModifiers(0);

    // Drag starting on an item past 6px threshold transitions to marquee
    iv.ClearSelection();
    iv.MouseDown(50, 50, 1);
    iv.MouseMove(210, 100);
    iv.MouseUp(210, 100, 1);
    AssertTrue('Item 0 selected by item drag marquee', iv.IsItemSelected(0));
    AssertTrue('Item 1 selected by item drag marquee', iv.IsItemSelected(1));
  finally
    iv.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestIconViewJapaneseCJKWrap();
var
  iv: TFtIconView;
  fnt: TFtFont;
  line1, line2: string;
begin
  iv := TFtIconView.Create(nil);
  try
    fnt := FtGetSystemFont();

    // 1. Japanese document title wrapping across two lines without broken UTF-8 byte slices
    iv.WrapTwoLines('NINAITE【退職届】 - DIO OKKY AFFRIZA_annotated.pdf', fnt, 100.0, line1, line2);
    AssertTrue('Line 1 is not empty', line1 <> '');
    AssertTrue('Line 2 is not empty', line2 <> '');
    AssertTrue('Line 1 starts with NINAITE', Pos('NINAITE', line1) = 1);
    AssertTrue('Line 2 contains ellipsis or continued text', Length(line2) > 0);
    // Verify line 1 ends with clean complete UTF-8 byte (退 = $E9 $80 $80)
    AssertEquals('Line 1 ends with complete kanji byte', $80, Byte(line1[Length(line1)]));

    // 2. Japanese with combining voiced sound marks (TeraBox初心者ガイド.pdf)
    iv.WrapTwoLines('TeraBox初心者ガイド.pdf', fnt, 100.0, line1, line2);
    AssertTrue('TeraBox line 1 not empty', line1 <> '');
    AssertTrue('TeraBox line 2 not empty', line2 <> '');
    AssertTrue('TeraBox line 1 starts with TeraBox', Pos('TeraBox', line1) = 1);

    // 3. Document with brackets (健康診断（インドネシア語）.pdf)
    iv.WrapTwoLines('健康診断（インドネシア語）.pdf', fnt, 100.0, line1, line2);
    AssertTrue('Kenkou line 1 not empty', line1 <> '');
    AssertTrue('Kenkou line 2 not empty', line2 <> '');

    // 4. Document with brackets and numbers (【BCB】有紹エントリーシート（2025.7.1）.pdf)
    iv.WrapTwoLines('【BCB】有紹エントリーシート（2025.7.1）.pdf', fnt, 100.0, line1, line2);
    AssertTrue('BCB line 1 starts with opening bracket', Pos('【BCB】', line1) = 1);
    AssertTrue('BCB line 2 not empty', line2 <> '');
  finally
    iv.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestSegmentedControl();
var
  sc: TFtSegmentedControl;
  nb: TFtNotebook;
  p1, p2, p3: TFtTabPage;
  buf: array[0..39, 0..199] of TBgraPixel;
  canvas: TFtCanvasCPU;
begin
  sc := TFtSegmentedControl.Create(nil);
  try
    sc.SetBounds(0, 0, 200, 34);
    AssertEquals('Initial segment count is 0', 0, sc.SegmentCount);
    AssertEquals('Initial selected index is -1', -1, sc.SelectedIndex);

    sc.ItemsText := '100%, 125%, 150%, 175%, 200%';
    AssertEquals('Parsed segment count is 5', 5, sc.SegmentCount);
    AssertEquals('Default selected index is 0', 0, sc.SelectedIndex);
    AssertEquals('Selected text is 100%', '100%', sc.SelectedText);

    sc.SelectedIndex := 2;
    AssertEquals('Updated selected index is 2', 2, sc.SelectedIndex);
    AssertEquals('Selected text is 150%', '150%', sc.SelectedText);

    // Hit testing
    AssertEquals('Hit test segment 0', 0, sc.HitTestSegment(20, 15));
    AssertEquals('Hit test segment 2', 2, sc.HitTestSegment(100, 15));
    AssertEquals('Hit test segment 4', 4, sc.HitTestSegment(180, 15));
    AssertEquals('Hit test out of bounds', -1, sc.HitTestSegment(-5, 15));

    // Mouse click selection
    sc.MouseDown(20, 15, 1);
    sc.MouseUp(20, 15, 1);
    AssertEquals('Mouse click selected segment 0', 0, sc.SelectedIndex);

    // Window coordinate hit testing with non-zero X, Y
    sc.SetBounds(100, 50, 200, 34);
    AssertEquals('Window coord hit test segment 0', 0, sc.HitTestSegment(120, 65));
    AssertEquals('Window coord hit test segment 2', 2, sc.HitTestSegment(200, 65));
    AssertEquals('Window coord hit test segment 4', 4, sc.HitTestSegment(280, 65));
    AssertEquals('Window coord hit test out of bounds', -1, sc.HitTestSegment(50, 65));

    // Mouse click selection with window coordinates
    sc.MouseDown(200, 65, 1);
    sc.MouseUp(200, 65, 1);
    AssertEquals('Mouse click selected segment 2 with window coords', 2, sc.SelectedIndex);

    // Reset selection for keyboard navigation
    sc.SelectedIndex := 0;

    // Keyboard navigation
    sc.KeyDown($FF53, 0, ''); // Right Arrow
    AssertEquals('Right arrow moved to segment 1', 1, sc.SelectedIndex);
    sc.KeyDown($FF51, 0, ''); // Left Arrow
    AssertEquals('Left arrow moved back to segment 0', 0, sc.SelectedIndex);

    // Test Notebook attachment
    nb := TFtNotebook.Create(nil);
    try
      p1 := nb.AddTab('Tab One');
      p2 := nb.AddTab('Tab Two');
      p3 := nb.AddTab('Tab Three');

      sc.ClearSegments();
      sc.AttachToNotebook(nb);
      AssertEquals('Attached notebook populated segments', 3, sc.SegmentCount);
      AssertEquals('First segment text matches tab 1', 'Tab One', sc.GetSegmentText(0));

      sc.SelectedIndex := 1;
      AssertEquals('Notebook active index synchronized', 1, nb.ActiveIndex);
    finally
      nb.Free();
    end;

    // Test drawing without crash
    canvas := TFtCanvasCPU.Create(@buf[0, 0], 200, 40);
    try
      sc.Draw(canvas);
    finally
      canvas.Free();
    end;
  finally
    sc.Free();
  end;
end;

procedure TFtDesktopWidgetsTest.TestPopupMenuCanvasRendering();
var
  canvas: TFtCanvasCPU;
  buf: array[0..199, 0..199] of TBgraPixel;
  theme: TFtTheme;
  bg, hovBg: TFtRgbColor;
begin
  FillChar(buf, SizeOf(buf), 0);
  canvas := TFtCanvasCPU.Create(@buf[0, 0], 200, 200);
  try
    theme := FtGetTheme();

    // Test direct menu canvas routines in Dark Mode
    theme.DarkMode := True;
    theme.DrawPopupMenuPlate(canvas, 10, 10, 180, 180, 6.0);
    theme.DrawMenuHeader(canvas, 10, 14, 180, 20, 'Window Actions');
    theme.DrawMenuSeparator(canvas, 10, 36, 180);
    theme.DrawPopupMenuItem(canvas, 14, 40, 172, 24, 'Minimize', 'Alt+F9', nil, False, True, False, False, 'wb:minimize');
    theme.DrawPopupMenuItem(canvas, 14, 64, 172, 24, 'Maximize', 'Alt+F10', nil, True, True, False, False, 'wb:maximize');
    theme.DrawPopupMenuItem(canvas, 14, 88, 172, 24, 'Always on Top', '', nil, False, True, True, False, '✓');
    theme.DrawPopupMenuItem(canvas, 14, 112, 172, 24, 'Roll Up (Shade)', '', nil, False, True, False, False, 'wb:shade');
    theme.DrawMenuSeparator(canvas, 10, 138, 180);
    theme.DrawPopupMenuItem(canvas, 14, 142, 172, 24, 'Close Window', 'Alt+F4', nil, False, True, False, False, 'wb:close');

    // Test Light Mode
    theme.DarkMode := False;
    theme.DrawPopupMenuPlate(canvas, 10, 10, 180, 180, 6.0);
    theme.DrawMenuHeader(canvas, 10, 14, 180, 20, 'Window Actions');
    theme.DrawMenuSeparator(canvas, 10, 36, 180);
    theme.DrawPopupMenuItem(canvas, 14, 40, 172, 24, 'Minimize', 'Alt+F9', nil, False, True, False, False, '—');
    theme.DrawPopupMenuItem(canvas, 14, 64, 172, 24, 'Maximize', 'Alt+F10', nil, True, True, False, False, '⤢');

    // Test Theme menu color queries
    theme.DarkMode := True;
    bg := theme.GetMenuBackground();
    AssertTrue('Menu bg dark R in range', (bg.R >= 0.0) and (bg.R <= 1.0));
    AssertTrue('Menu bg dark G in range', (bg.G >= 0.0) and (bg.G <= 1.0));
    AssertTrue('Menu bg dark B in range', (bg.B >= 0.0) and (bg.B <= 1.0));

    hovBg := theme.GetMenuHoverBackground();
    AssertTrue('Menu hover bg R in range', (hovBg.R >= 0.0) and (hovBg.R <= 1.0));
    AssertTrue('Menu hover bg G in range', (hovBg.G >= 0.0) and (hovBg.G <= 1.0));
    AssertTrue('Menu hover bg B in range', (hovBg.B >= 0.0) and (hovBg.B <= 1.0));
  finally
    canvas.Free();
  end;
end;

{ TFtEGLBackendTest }

procedure TFtEGLBackendTest.HandleGLDraw(Sender: TObject; AWidth, AHeight: Integer);
begin
  FGLDrawCalled := True;
  AssertEquals('GLDraw Width matches', 200, AWidth);
  AssertEquals('GLDraw Height matches', 200, AHeight);
end;

procedure TFtEGLBackendTest.TestEGLAvailability();
begin
  AssertTrue('FloriaEGLIsAvailable returns true on Linux/Mesa', FloriaEGLIsAvailable());
  AssertTrue('FtEGLIsAvailable returns true with GL symbols', FtEGLIsAvailable());
end;

procedure TFtEGLBackendTest.TestEGLWindowCreation();
var
  win: TFtEGLWindow;
begin
  win := TFtEGLWindow.Create(400, 300, 'EGL Test Window');
  try
    AssertNotNull('EGL Window created', win);
    AssertTrue('EGL Window is hardware accelerated', win.IsHardwareAccelerated);
    AssertTrue('EGLDisplay is non-null', win.EGLDisplay <> nil);
    AssertTrue('EGLContext is non-null', win.EGLContext <> nil);
    AssertTrue('EGLSurface is non-null', win.EGLSurface <> nil);
    AssertEquals('Default swap interval is 1', 1, win.SwapInterval);

    win.SwapInterval := 0;
    AssertEquals('Updated swap interval to 0', 0, win.SwapInterval);

    AssertTrue('MakeCurrent succeeds', win.MakeCurrent());
    win.ReleaseCurrent();
  finally
    win.Free();
  end;
end;

procedure TFtEGLBackendTest.TestEnableEGLBackend();
var
  win: TFtWindow;
begin
  AssertFalse('Default EGL backend is not enabled', FtIsEGLEnabled());

  AssertTrue('FtEnableEGLBackend(True) succeeds', FtEnableEGLBackend(True));
  AssertTrue('FtIsEGLEnabled is true', FtIsEGLEnabled());

  win := FtCreateWindow(300, 200, 'Created via factory');
  try
    AssertTrue('Window is TFtEGLWindow', win is TFtEGLWindow);
    AssertTrue('Window is hardware accelerated', TFtEGLWindow(win).IsHardwareAccelerated);
  finally
    win.Free();
  end;

  // Revert back to software X11
  AssertTrue('FtEnableEGLBackend(False) succeeds', FtEnableEGLBackend(False));
  AssertFalse('FtIsEGLEnabled is false', FtIsEGLEnabled());

  win := FtCreateWindow(300, 200, 'Created via fallback factory');
  try
    AssertTrue('Window is TFtX11Window', win is TFtX11Window);
  finally
    win.Free();
  end;
end;

procedure TFtEGLBackendTest.TestEGLWindowRepaintAndResize();
var
  win: TFtEGLWindow;
  btn: TFtButton;
begin
  win := TFtEGLWindow.Create(320, 240, 'EGL Repaint Test');
  try
    win.Visible := True;
    btn := TFtButton.Create(win);
    btn.X := 20;
    btn.Y := 20;
    btn.Width := 120;
    btn.Height := 36;
    btn.Text := 'GPU Button';
    btn.Visible := True;

    // Full Repaint test
    win.Repaint();
    AssertFalse('NeedsRepaint false after repaint', win.NeedsRepaint);

    // Partial Repaint test
    btn.Invalidate();
    AssertTrue('HasDirtyRect after button invalidate', win.HasDirtyRect);
    win.Repaint();
    AssertFalse('HasDirtyRect false after repaint', win.HasDirtyRect);

    // Resize test
    win.Resize(480, 360);
    AssertEquals('Width updated', 480, win.Width);
    AssertEquals('Height updated', 360, win.Height);
    win.Repaint();
    AssertFalse('NeedsRepaint false after resize repaint', win.NeedsRepaint);
  finally
    win.Free();
  end;
end;

procedure TFtEGLBackendTest.TestCustomGLDraw();
var
  win: TFtEGLWindow;
begin
  FGLDrawCalled := False;
  win := TFtEGLWindow.Create(200, 200, 'Custom GL Test');
  try
    win.OnGLDraw := @HandleGLDraw;
    win.Repaint();
    AssertTrue('OnGLDraw callback executed during Repaint', FGLDrawCalled);
  finally
    win.Free();
  end;
end;

procedure TFtEGLBackendTest.TestSharedEGLContextAcrossWindows();
var
  win1, win2: TFtEGLWindow;
  gl: TGLEngine;
  texId: Cardinal;
begin
  win1 := TFtEGLWindow.Create(400, 300, 'Window 1');
  try
    win2 := TFtEGLWindow.Create(400, 300, 'Window 2');
    try
      AssertNotNull('win1 context exists', win1.EGLContext);
      AssertNotNull('win2 context exists', win2.EGLContext);

      gl := FloriaGL();
      AssertTrue('OpenGL is available', gl.Available);

      // Generate texture in win1's context
      AssertTrue('MakeCurrent win1 succeeds', win1.MakeCurrent());
      texId := 0;
      gl.GenTextures(1, @texId);
      AssertTrue('Texture generated in win1', texId <> 0);
      gl.BindTexture(GL_TEXTURE_2D, texId);
      win1.ReleaseCurrent();

      // Verify texture is accessible in win2's shared context
      AssertTrue('MakeCurrent win2 succeeds', win2.MakeCurrent());
      gl.BindTexture(GL_TEXTURE_2D, texId);
      AssertEquals('No GL error binding shared texture in win2', Integer(GL_NO_ERROR), Integer(gl.GetError()));
      gl.DeleteTextures(1, @texId);
      win2.ReleaseCurrent();
    finally
      win2.Free();
    end;
  finally
    win1.Free();
  end;
end;

{ TFtWindowModalTest }

procedure TFtWindowModalTest.TestModalProperty();
var
  win: TFtWindow;
begin
  win := FtCreateWindow(300, 200, 'Test Modal Prop');
  try
    AssertFalse('Initially not modal', win.IsModal);
    win.IsModal := True;
    AssertTrue('IsModal True after set', win.IsModal);
    win.IsModal := False;
    AssertFalse('IsModal False after unset', win.IsModal);
  finally
    win.Free();
  end;
end;

procedure TFtWindowModalTest.TestBringToFront();
var
  win1, win2: TFtWindow;
begin
  win1 := FtCreateWindow(300, 200, 'Win1');
  win2 := FtCreateWindow(300, 200, 'Win2');
  try
    win1.BringToFront();
    AssertTrue('win1 is active after BringToFront', FtGetActiveWindow() = win1);
    win2.BringToFront();
    AssertTrue('win2 is active after BringToFront', FtGetActiveWindow() = win2);
  finally
    win2.Free();
    win1.Free();
  end;
end;

procedure MockModalProcessEvents();
begin
  if Assigned(GModalWindow) then
    GModalWindow.ModalResult := mrOk;
end;

procedure TFtWindowModalTest.TestModalShowAndResult();
var
  win: TFtWindow;
  res: Integer;
begin
  win := FtCreateWindow(300, 200, 'Test Modal Loop');
  try
    FtRegisterProcessEventsProc(@MockModalProcessEvents);
    try
      res := win.ShowModal();
      AssertEquals('ShowModal returns mrOk', mrOk, res);
      AssertFalse('IsModal restored to False', win.IsModal);
      AssertNull('GModalWindow restored to nil', GModalWindow);
    finally
      FtRegisterProcessEventsProc(nil);
    end;
  finally
    win.Free();
  end;
end;

procedure TFtWindowModalTest.TestWindowTypeDialog();
var
  dlg: TFtWindow;
begin
  dlg := FtCreateWindow(400, 300, 'Test Dialog', ftwtDialog);
  try
    AssertEquals('WindowType is ftwtDialog', Ord(ftwtDialog), Ord(dlg.WindowType));
    dlg.BringToFront();
    AssertTrue('dlg is active window', FtGetActiveWindow() = dlg);
  finally
    dlg.Free();
  end;
end;

type
  TInsetCallbackHelper = class
  public
    Called: Boolean;
    LastInset: TFtWindowControlsInset;
    procedure HandleInsetChanged(Sender: TObject; const AInset: TFtWindowControlsInset);
  end;

procedure TInsetCallbackHelper.HandleInsetChanged(Sender: TObject; const AInset: TFtWindowControlsInset);
begin
  Called := True;
  LastInset := AInset;
end;

procedure TFtWindowModalTest.TestExtendedClientArea();
var
  win: TFtWindow;
  helper: TInsetCallbackHelper;
  ins: TFtWindowControlsInset;
begin
  win := FtCreateWindow(400, 300, 'Test ECA Window');
  helper := TInsetCallbackHelper.Create();
  try
    AssertFalse('Default ExtendedClientArea is False', win.ExtendedClientArea);
    AssertEquals('Default Inset Left is 0', 0, win.WindowControlsInset.Left);
    AssertEquals('Default Inset Right is 0', 0, win.WindowControlsInset.Right);
    AssertEquals('Default Inset Top is 0', 0, win.WindowControlsInset.Top);
    AssertEquals('Default Inset Bottom is 0', 0, win.WindowControlsInset.Bottom);

    win.OnControlsInsetChanged := @helper.HandleInsetChanged;
    win.ExtendedClientArea := True;
    AssertTrue('ExtendedClientArea set to True', win.ExtendedClientArea);

    ins.Left := 0;
    ins.Right := 130;
    ins.Top := 36;
    ins.Bottom := 0;
    win.WindowControlsInset := ins;
    win.OnWindowControlsInsetChanged();

    AssertTrue('Callback was invoked', helper.Called);
    AssertEquals('Inset Right is 130', 130, helper.LastInset.Right);
    AssertEquals('Inset Top is 36', 36, helper.LastInset.Top);

    win.ExtendedClientArea := False;
    AssertFalse('ExtendedClientArea set to False', win.ExtendedClientArea);
    AssertEquals('Reset Inset Right is 0', 0, win.WindowControlsInset.Right);
    AssertEquals('Reset Inset Top is 0', 0, win.WindowControlsInset.Top);

    win.BeginWindowMove(100, 100);
    win.BeginWindowResize(100, 100, 8);
  finally
    helper.Free();
    win.Free();
  end;
end;

{ TFtCanvasAndShapingTest }

procedure TFtCanvasAndShapingTest.TestCanvasPolymorphicDispatch();
var
  buf: Pointer;
  canvas: TFtCanvas;
  btn: TFtButton;
  txt: TFtLabel;
  sw: TFtSwitch;
begin
  GetMem(buf, 200 * 200 * 4);
  try
    FillChar(buf^, 200 * 200 * 4, 0);
    canvas := TFtCanvasCPU.Create(buf, 200, 200);
    try
      // Verify basic canvas polymorphic operations
      canvas.Clear(0.1, 0.1, 0.1);
      canvas.DrawRect(10, 10, 50, 50, 1.0, 0.0, 0.0, 1.0);
      canvas.DrawRoundedRect(70, 10, 50, 50, 6.0, 0.0, 1.0, 0.0, 1.0);
      canvas.DrawLine(10, 80, 100, 80, 2.0, 0.0, 0.0, 1.0, 1.0);

      // Verify widget drawing to TFtCanvas base class
      btn := TFtButton.Create(nil);
      try
        btn.X := 10;
        btn.Y := 100;
        btn.Width := 80;
        btn.Height := 30;
        btn.Text := 'PolyButton';
        btn.Draw(canvas);
      finally
        btn.Free();
      end;

      txt := TFtLabel.Create(nil, 'PolyText');
      try
        txt.X := 10;
        txt.Y := 140;
        txt.Width := 80;
        txt.Height := 24;
        txt.Draw(canvas);
      finally
        txt.Free();
      end;

      sw := TFtSwitch.Create(nil);
      try
        sw.X := 100;
        sw.Y := 100;
        sw.Width := 50;
        sw.Height := 28;
        sw.Draw(canvas);
      finally
        sw.Free();
      end;
    finally
      canvas.Free();
    end;
  finally
    FreeMem(buf);
  end;
end;

procedure TFtCanvasAndShapingTest.TestHarfBuzzAndBiDiShaping();
var
  fnt: TFtFont;
  shaped: TFloriaShapedRun;
  shapedW: Double;
  bidiStr: string;
begin
  // BiDi detection
  AssertFalse('Latin text is not RTL', TFloriaBiDi.HasRTL('Hello World'));
  AssertTrue('Arabic text has RTL', TFloriaBiDi.HasRTL('مرحبا بالعالم'));
  AssertTrue('Hebrew text has RTL', TFloriaBiDi.HasRTL('שלום עולם'));

  // BiDi shaping
  bidiStr := TFloriaBiDi.ProcessBidiAndShape('مرحبا');
  AssertTrue('Shaped Arabic string is non-empty', bidiStr <> '');

  // HarfBuzz text shaping pipeline
  fnt := FtGetSystemFont();
  if Assigned(fnt) then
  begin
    shaped := FloriaShapeText(fnt, 'Floria Toolkit Typography Pipeline');
    AssertTrue('Shaped run has glyphs', Length(shaped) > 0);
    shapedW := FloriaShapedRunWidth(shaped);
    AssertTrue('Shaped run has positive width', shapedW > 0.0);
  end;
end;

procedure TFtCanvasAndShapingTest.TestTextWidgetBiDiCaretAndSelection();
var
  entry: TFtTextInput;
  txt: TFtLabel;
begin
  entry := TFtTextInput.Create(nil);
  try
    entry.X := 10;
    entry.Y := 10;
    entry.Width := 200;
    entry.Height := 32;
    entry.Text := 'مرحبا'; // 5 Arabic characters
    AssertEquals('Arabic entry CharCount is 5', 5, entry.CharCount());

    // Hit testing RTL text: leftmost pixel corresponds to end of RTL string
    AssertTrue('HitTestChar near right is beginning of RTL string', entry.HitTestChar(190) <= 2);
    AssertTrue('HitTestChar near left is end of RTL string', entry.HitTestChar(15) >= 3);

    // Selection
    entry.SelectAll();
    AssertTrue('Has selection', entry.HasSelection());
    AssertEquals('Selected text is full Arabic text', 'مرحبا', entry.GetSelectedText());
    entry.ClearSelection();
    AssertFalse('No selection after clear', entry.HasSelection());
  finally
    entry.Free();
  end;

  txt := TFtLabel.Create(nil, 'مرحبا بالعالم');
  try
    txt.X := 10;
    txt.Y := 10;
    txt.Width := 200;
    txt.Height := 30;
    txt.Selectable := True;
    AssertTrue('TFtLabel CharCount > 0', txt.CharCount() > 0);
    txt.SelectAll();
    AssertEquals('Selected text matches', 'مرحبا بالعالم', txt.SelectedText);
  finally
    txt.Free();
  end;
end;

procedure TFtCanvasAndShapingTest.TestTextAreaBiDiCaretAndLines();
var
  ta: TFtTextArea;
begin
  ta := TFtTextArea.Create(nil);
  try
    ta.X := 10;
    ta.Y := 10;
    ta.Width := 250;
    ta.Height := 150;
    ta.Text := 'Line 1: Latin text' + LineEnding + 'السطر الثاني: عربي' + LineEnding + 'Line 3: End';
    AssertTrue('Text has lines', ta.Text <> '');

    // Caret and line queries
    ta.SelectAll();
    AssertTrue('TextArea has selection', ta.HasSelection());
    ta.ClearSelection();
    AssertFalse('TextArea selection cleared', ta.HasSelection());
  finally
    ta.Free();
  end;
end;

procedure TFtCanvasAndShapingTest.TestBiDiMixedSelectionSpansAndVisualCaret();
var
  entry: TFtTextInput;
  ta: TFtTextArea;
  lbl: TFtLabel;
  img: TFloriaImage;
  canvasCPU: TFtCanvasCPU;
  fnt: TFtFont;
  spans: TFloriaTextSpanArray;
  layout: TFloriaTextLayout;
  x1, x2: Integer;
begin
  // 1. TFtTextInput visual caret & cluster deletion & Arabic word boundaries
  entry := TFtTextInput.Create(nil);
  try
    entry.SetBounds(10, 10, 240, 32);
    entry.Text := 'مرحبا، بالعالم';
    // Move to logical start (Home) -> rightmost visual edge
    entry.KeyDown($FF50, 0, '');
    AssertEquals('Home sets cursor to 0', 0, entry.CursorPos);
    // Left Arrow on RTL moves visually left -> logical index advances
    entry.KeyDown($FF51, 0, '');
    AssertEquals('Left arrow in RTL steps logically to 1', 1, entry.CursorPos);
    // Shift+Left extends selection logically
    entry.KeyDown($FF51, 1, '');
    AssertEquals('Shift+Left extends cursor to 2', 2, entry.CursorPos);
    AssertTrue('Selection active', entry.HasSelection());
    // Right Arrow without Shift collapses to rightmost visual edge of selection ([1..2] -> right edge is 1)
    entry.KeyDown($FF53, 0, '');
    AssertFalse('Selection collapsed', entry.HasSelection());
    AssertEquals('Right collapse moved to rightmost visual edge (1)', 1, entry.CursorPos);

    // SelectWordAt stops at Arabic comma U+060C
    entry.SelectWordAt(1);
    AssertEquals('Arabic word selection stops before comma', 'مرحبا', entry.GetSelectedText());

    // Combining mark cluster Backspace ('مَرْ') removes base+mark unit cleanly
    entry.Text := 'بَ';
    entry.KeyDown($FF08, 0, ''); // Backspace
    AssertEquals('Backspace removes base+combining mark cluster cleanly', '', entry.Text);
  finally
    entry.Free();
  end;

  // 2. Mixed BiDi selection spans + clip-masked canvas rendering across Entry, TextArea, Label
  fnt := FtGetSystemFont();
  AssertNotNull('System font loaded', fnt);
  layout := fnt.GetTextLayout('Hello مرحبا world', fbbAuto);
  spans := FloriaLayoutGetSelectionSpans(layout, 2, 9);
  AssertEquals('Mixed cross-run selection emits 2 visual highlight rects', 2, Length(spans));

  img := TFloriaImage.Create(320, 220);
  try
    canvasCPU := TFtCanvasCPU.Create(img);
    try
      canvasCPU.Clear(1.0, 1.0, 1.0);

      entry := TFtTextInput.Create(nil);
      entry.SetBounds(10, 10, 300, 34);
      entry.Text := 'Hello مرحبا world';
      x1 := Round(18 + spans[0].Left + 1);
      x2 := Round(18 + spans[1].Left + 5);
      entry.MouseDown(x1, 20, 1);
      entry.MouseMove(x2, 20);
      entry.MouseUp(x2, 20, 1);
      AssertTrue('Entry drag across mixed BiDi produced selection', entry.HasSelection());
      entry.Draw(canvasCPU);
      entry.Free();

      ta := TFtTextArea.Create(nil);
      ta.SetBounds(10, 54, 300, 90);
      ta.Text := 'مرحبا بالعالم' + #10 + 'Hello مرحبا 123';
      ta.SelectAll();
      ta.Draw(canvasCPU);
      ta.Free();

      lbl := TFtLabel.Create(nil, 'Hello مرحبا، عالم!');
      lbl.SetBounds(10, 154, 300, 40);
      lbl.Selectable := True;
      lbl.SelectWordAt(7);
      AssertEquals('TFtLabel SelectWordAt extracts Arabic word without comma', 'مرحبا', lbl.SelectedText);
      lbl.Draw(canvasCPU);
      lbl.Free();
    finally
      canvasCPU.Free();
    end;
  finally
    img.Free();
  end;
end;

procedure TFtCanvasAndShapingTest.TestEGLWindowGPUCanvasGLMode();
var
  win: TFtEGLWindow;
begin
  if not FtEGLIsAvailable() then Exit;

  win := TFtEGLWindow.Create(240, 180, 'GPU CanvasGL Test');
  try
    if win.IsHardwareAccelerated then
    begin
      AssertTrue('GPURendererMode is active', win.GPURendererMode);
      AssertTrue('CanvasGL is instantiated', Assigned(win.CanvasGL));
      AssertTrue('Window Canvas is polymorphic TFtCanvas', win.Canvas is TFtCanvas);

      // Repaint directly onto GPU canvas
      win.Repaint();
      AssertFalse('NeedsRepaint is false after GPU frame loop', win.NeedsRepaint);
    end;
  finally
    win.Free();
  end;
end;

{ TFtLayoutsTest }

procedure TFtLayoutsTest.TestHBoxFixedWithGap();
var
  win: TFtWindow;
  hbox: TFtHBox;
  b1, b2, b3: TFtButton;
begin
  win := TFtWindow.Create(500, 300, 'TestWin');
  try
    hbox := TFtHBox.Create(win);
    hbox.SetBounds(0, 0, 400, 40);
    hbox.Gap := 10.0;
    hbox.AlignItems := ftaiCenter;

    b1 := TFtButton.Create(hbox);
    b1.SetBounds(0, 0, 50, 30);

    b2 := TFtButton.Create(hbox);
    b2.SetBounds(0, 0, 60, 30);

    b3 := TFtButton.Create(hbox);
    b3.SetBounds(0, 0, 70, 30);

    hbox.UpdateLayout();

    AssertEquals('b1 X', 0, b1.X);
    AssertEquals('b1 Width', 50, b1.Width);
    AssertEquals('b1 Y', 5, b1.Y);

    AssertEquals('b2 X', 60, b2.X);
    AssertEquals('b2 Width', 60, b2.Width);

    AssertEquals('b3 X', 130, b3.X);
    AssertEquals('b3 Width', 70, b3.Width);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestHBoxFlexGrow();
var
  win: TFtWindow;
  hbox: TFtHBox;
  b1, b2: TFtButton;
  entry: TFtTextInput;
begin
  win := TFtWindow.Create(600, 300, 'TestWin');
  try
    hbox := TFtHBox.Create(win);
    hbox.SetBounds(0, 0, 500, 40);
    hbox.Gap := 10.0;

    b1 := TFtButton.Create(hbox);
    b1.SetBounds(0, 0, 50, 30);
    b1.FlexGrow := 0.0;

    entry := TFtTextInput.Create(hbox);
    entry.SetBounds(0, 0, 0, 30);
    entry.FlexGrow := 1.0;
    entry.FlexBasis := 0.0;

    b2 := TFtButton.Create(hbox);
    b2.SetBounds(0, 0, 50, 30);
    b2.FlexGrow := 0.0;

    hbox.UpdateLayout();

    AssertEquals('b1 X', 0, b1.X);
    AssertEquals('b1 Width', 50, b1.Width);

    AssertEquals('entry X', 60, entry.X);
    AssertEquals('entry Width', 380, entry.Width);

    AssertEquals('b2 X', 450, b2.X);
    AssertEquals('b2 Width', 50, b2.Width);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestVBoxStackingAndStretch();
var
  win: TFtWindow;
  vbox: TFtVBox;
  b1, b2, b3: TFtButton;
begin
  win := TFtWindow.Create(500, 500, 'TestWin');
  try
    vbox := TFtVBox.Create(win);
    vbox.SetBounds(0, 0, 200, 300);
    vbox.Gap := 8.0;
    vbox.AlignItems := ftaiStretch;

    b1 := TFtButton.Create(vbox);
    b1.SetBounds(0, 0, 50, 30);

    b2 := TFtButton.Create(vbox);
    b2.SetBounds(0, 0, 60, 40);

    b3 := TFtButton.Create(vbox);
    b3.SetBounds(0, 0, 70, 50);

    vbox.UpdateLayout();

    AssertEquals('b1 Width', 200, b1.Width);
    AssertEquals('b1 Y', 0, b1.Y);
    AssertEquals('b1 Height', 30, b1.Height);

    AssertEquals('b2 Width', 200, b2.Width);
    AssertEquals('b2 Y', 38, b2.Y);
    AssertEquals('b2 Height', 40, b2.Height);

    AssertEquals('b3 Width', 200, b3.Width);
    AssertEquals('b3 Y', 86, b3.Y);
    AssertEquals('b3 Height', 50, b3.Height);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestJustifyContentCenterAndEnd();
var
  win: TFtWindow;
  hbox: TFtHBox;
  b1, b2: TFtButton;
begin
  win := TFtWindow.Create(500, 300, 'TestWin');
  try
    hbox := TFtHBox.Create(win);
    hbox.SetBounds(0, 0, 300, 40);
    hbox.Gap := 0.0;

    b1 := TFtButton.Create(hbox);
    b1.SetBounds(0, 0, 50, 30);

    b2 := TFtButton.Create(hbox);
    b2.SetBounds(0, 0, 50, 30);

    hbox.JustifyContent := ftjcCenter;
    hbox.UpdateLayout();
    AssertEquals('Center b1 X', 100, b1.X);
    AssertEquals('Center b2 X', 150, b2.X);

    hbox.JustifyContent := ftjcEnd;
    hbox.UpdateLayout();
    AssertEquals('End b1 X', 200, b1.X);
    AssertEquals('End b2 X', 250, b2.X);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestSpacer();
var
  win: TFtWindow;
  hbox: TFtHBox;
  bLeft, bRight: TFtButton;
  spacer: TFtSpacer;
begin
  win := TFtWindow.Create(600, 300, 'TestWin');
  try
    hbox := TFtHBox.Create(win);
    hbox.SetBounds(0, 0, 400, 40);
    hbox.Gap := 0.0;

    bLeft := TFtButton.Create(hbox);
    bLeft.SetBounds(0, 0, 60, 30);

    spacer := hbox.AddSpacer();

    bRight := TFtButton.Create(hbox);
    bRight.SetBounds(0, 0, 80, 30);

    hbox.UpdateLayout();

    AssertEquals('bLeft X', 0, bLeft.X);
    AssertEquals('bLeft Width', 60, bLeft.Width);

    AssertEquals('spacer X', 60, spacer.X);
    AssertEquals('spacer Width', 260, spacer.Width);

    AssertEquals('bRight X', 320, bRight.X);
    AssertEquals('bRight Width', 80, bRight.Width);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestWindowRootLayoutReflow();
var
  win: TFtWindow;
  vbox: TFtVBox;
  topBar, bottomBar: TFtHBox;
  centerPanel: TFtContainer;
  btnInBottom: TFtButton;
begin
  win := TFtWindow.Create(400, 300, 'TestWin');
  try
    vbox := TFtVBox.Create(win);
    vbox.Gap := 0.0;

    topBar := TFtHBox.Create(vbox);
    topBar.Height := 40;
    topBar.FlexGrow := 0.0;

    centerPanel := TFtContainer.Create(vbox);
    centerPanel.FlexGrow := 1.0;
    centerPanel.FlexBasis := 0.0;

    bottomBar := TFtHBox.Create(vbox);
    bottomBar.Height := 40;
    bottomBar.FlexGrow := 0.0;
    bottomBar.AlignItems := ftaiCenter;

    btnInBottom := TFtButton.Create(bottomBar);
    btnInBottom.SetBounds(0, 0, 80, 30);

    win.RootLayout := vbox;

    AssertEquals('Initial VBox Width', 400, vbox.Width);
    AssertEquals('Initial VBox Height', 300, vbox.Height);
    AssertEquals('Initial CenterPanel Height', 220, centerPanel.Height);
    AssertEquals('Initial BottomBar Y', 260, bottomBar.Y);
    AssertEquals('Initial BtnInBottom Y (nested)', 265, btnInBottom.Y);

    win.Resize(700, 600, False);

    AssertEquals('Resized VBox Width', 700, vbox.Width);
    AssertEquals('Resized VBox Height', 600, vbox.Height);
    AssertEquals('TopBar Width', 700, topBar.Width);
    AssertEquals('TopBar Height', 40, topBar.Height);
    AssertEquals('BottomBar Y', 560, bottomBar.Y);
    AssertEquals('Resized BtnInBottom Y (nested)', 565, btnInBottom.Y);
    AssertEquals('Resized CenterPanel Height', 520, centerPanel.Height);
    AssertEquals('Resized CenterPanel Width', 700, centerPanel.Width);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestHBoxFlexWrap();
var
  win: TFtWindow;
  hbox: TFtHBox;
  b1, b2, b3, b4: TFtButton;
begin
  win := TFtWindow.Create(200, 200, 'WrapWin');
  try
    hbox := TFtHBox.Create(win);
    hbox.SetBounds(0, 0, 200, 200);
    hbox.Wrap := ftfwWrap;
    hbox.Gap := 10.0;

    b1 := TFtButton.Create(hbox);
    b1.SetBounds(0, 0, 80, 30);
    b2 := TFtButton.Create(hbox);
    b2.SetBounds(0, 0, 80, 30);
    b3 := TFtButton.Create(hbox);
    b3.SetBounds(0, 0, 80, 40);
    b4 := TFtButton.Create(hbox);
    b4.SetBounds(0, 0, 80, 25);

    hbox.UpdateLayout();

    // Line 1:
    AssertEquals('b1 X', 0, b1.X);
    AssertEquals('b1 Y', 0, b1.Y);
    AssertEquals('b2 X', 90, b2.X);
    AssertEquals('b2 Y', 0, b2.Y);

    // Line 2 (Y starts after line 1 cross size 30 + gap 10 = 40):
    AssertEquals('b3 X', 0, b3.X);
    AssertEquals('b3 Y', 40, b3.Y);
    AssertEquals('b4 X', 90, b4.X);
    AssertEquals('b4 Y', 40, b4.Y);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestHBoxFlexWrapReverse();
var
  win: TFtWindow;
  hbox: TFtHBox;
  b1, b2: TFtButton;
begin
  win := TFtWindow.Create(200, 200, 'WrapRevWin');
  try
    hbox := TFtHBox.Create(win);
    hbox.SetBounds(0, 0, 200, 200);
    hbox.Wrap := ftfwWrapReverse;
    hbox.Gap := 10.0;

    b1 := TFtButton.Create(hbox);
    b1.SetBounds(0, 0, 120, 30);
    b2 := TFtButton.Create(hbox);
    b2.SetBounds(0, 0, 120, 40);

    hbox.UpdateLayout();

    // Total cross = 30 + 10 + 40 = 80. Line 0 placed at bottom (Y=50), Line 1 at top (Y=0)
    AssertEquals('b1 Y in wrap-reverse', 50, b1.Y);
    AssertEquals('b2 Y in wrap-reverse', 0, b2.Y);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestCssFlexboxProperties();
var
  win: TFtWindow;
  box: TFtFlexBox;
  b1, b2: TFtButton;
begin
  win := TFtWindow.Create(400, 300, 'CssFlexWin');
  try
    box := TFtFlexBox.Create(win);
    box.SetBounds(0, 0, 400, 300);
    box.Direction := ftfdRow;
    box.InlineStyle := 'flex-direction: column; gap: 15px; align-items: center;';

    b1 := TFtButton.Create(box);
    b1.SetBounds(0, 0, 100, 30);
    b1.InlineStyle := 'margin: 5px;';

    b2 := TFtButton.Create(box);
    b2.SetBounds(0, 0, 120, 40);

    box.UpdateLayout();

    AssertEquals('CSS flex-direction column', Ord(ftfdColumn), Ord(box.Direction));
    AssertEquals('CSS gap 15', 15.0, box.Gap);
    AssertEquals('CSS align-items center', Ord(ftaiCenter), Ord(box.AlignItems));

    // In column mode:
    // b1: Y = 5, X = 150
    AssertEquals('b1 Y with margin', 5, b1.Y);
    AssertEquals('b1 X centered with margin', 150, b1.X);

    // b2: Y = 5 + 30 + 5 + 15 = 55, X = 140
    AssertEquals('b2 Y', 55, b2.Y);
    AssertEquals('b2 X centered', 140, b2.X);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestFlexSplitter();
var
  win: TFtWindow;
  hbox: TFtHBox;
  b1, b2: TFtButton;
  spl: TFtSplitter;
begin
  win := TFtWindow.Create(500, 300, 'TestSplitterWin');
  try
    hbox := TFtHBox.Create(win);
    hbox.SetBounds(0, 0, 410, 100);
    hbox.Gap := 0.0;

    b1 := TFtButton.Create(hbox);
    b1.SetBounds(0, 0, 100, 100);
    b1.FlexGrow := 1.0;

    spl := hbox.AddSplitter(10.0);

    b2 := TFtButton.Create(hbox);
    b2.SetBounds(0, 0, 100, 100);
    b2.FlexGrow := 1.0;

    hbox.UpdateLayout();

    // 410 total width - 10 splitter = 400 remaining. Distributed 1:1 -> 200 each.
    AssertEquals('b1 X', 0, b1.X);
    AssertEquals('b1 Width', 200, b1.Width);
    AssertEquals('spl X', 200, spl.X);
    AssertEquals('spl Width', 10, spl.Width);
    AssertEquals('b2 X', 210, b2.X);
    AssertEquals('b2 Width', 200, b2.Width);

    // Test dragging: MouseDown on splitter at X=205, drag to X=255 (+50px)
    spl.MouseDown(205, 50, 1);
    spl.MouseMove(255, 50);
    spl.MouseUp(255, 50, 1);

    // After drag: b1 expands to 250, b2 shrinks to 150
    AssertEquals('Dragged b1 Width', 250, b1.Width);
    AssertEquals('Dragged spl X', 250, spl.X);
    AssertEquals('Dragged b2 Width', 150, b2.Width);

    // Test min pane clamping:
    spl.SetMinSizes(80.0, 80.0);
    spl.MouseDown(255, 50, 1);
    spl.MouseMove(380, 50); // huge drag to the right
    spl.MouseUp(380, 50, 1);

    // b2 min size is 80, so b2 cannot shrink below 80 -> b1 is at most 320
    AssertEquals('Clamped b2 Width min', 80, b2.Width);
    AssertEquals('Clamped b1 Width max', 320, b1.Width);
    AssertEquals('Clamped spl X', 320, spl.X);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestGrid2DLayout();
var
  win: TFtWindow;
  grid: TFtGrid;
  w00, w10, w01, w11, wSpan: TFtButton;
begin
  win := TFtWindow.Create(500, 400, 'TestGridWin');
  try
    grid := TFtGrid.Create(win);
    grid.SetBounds(0, 0, 310, 210);
    grid.ColumnGap := 10.0;
    grid.RowGap := 10.0;

    grid.SetColumnTemplate('100px 1fr');
    grid.SetRowTemplate('50px 1fr');

    w00 := TFtButton.Create(grid);
    grid.AddWidget(w00, 0, 0);

    w10 := TFtButton.Create(grid);
    grid.AddWidget(w10, 1, 0);

    w01 := TFtButton.Create(grid);
    grid.AddWidget(w01, 0, 1);

    w11 := TFtButton.Create(grid);
    grid.AddWidget(w11, 1, 1);

    grid.UpdateLayout();

    // Col 0: 100px, ColGap: 10px -> Col 1: 310 - 100 - 10 = 200px
    // Row 0: 50px, RowGap: 10px -> Row 1: 210 - 50 - 10 = 150px
    AssertEquals('w00 X', 0, w00.X);
    AssertEquals('w00 Y', 0, w00.Y);
    AssertEquals('w00 Width', 100, w00.Width);
    AssertEquals('w00 Height', 50, w00.Height);

    AssertEquals('w10 X', 110, w10.X);
    AssertEquals('w10 Y', 0, w10.Y);
    AssertEquals('w10 Width', 200, w10.Width);
    AssertEquals('w10 Height', 50, w10.Height);

    AssertEquals('w01 X', 0, w01.X);
    AssertEquals('w01 Y', 60, w01.Y);
    AssertEquals('w01 Width', 100, w01.Width);
    AssertEquals('w01 Height', 150, w01.Height);

    AssertEquals('w11 X', 110, w11.X);
    AssertEquals('w11 Y', 60, w11.Y);
    AssertEquals('w11 Width', 200, w11.Width);
    AssertEquals('w11 Height', 150, w11.Height);

    // Test spanning cell
    wSpan := TFtButton.Create(grid);
    grid.AddWidget(wSpan, 0, 2, 2, 1); // Row 2, spanning 2 cols
    grid.SetRowFixed(2, 40.0);
    grid.UpdateLayout();

    AssertEquals('wSpan X', 0, wSpan.X);
    AssertEquals('wSpan Width', 310, wSpan.Width);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestFormGrid();
var
  win: TFtWindow;
  form: TFtFormGrid;
  lbl1, lbl2, header: TFtLabel;
  edit1, edit2: TFtTextInput;
begin
  win := TFtWindow.Create(500, 400, 'TestFormWin');
  try
    form := TFtFormGrid.Create(win);
    form.SetBounds(0, 0, 400, 200);
    form.ColumnGap := 10.0;
    form.RowGap := 8.0;

    edit1 := TFtTextInput.Create(form);
    lbl1 := form.AddRow('Name:', edit1);

    edit2 := TFtTextInput.Create(form);
    lbl2 := form.AddRow('Server Hostname / Address:', edit2);

    header := form.AddSectionHeader('Network Credentials');

    form.UpdateLayout();

    // Column 0 is auto-sized to the widest label.
    // Both labels should have the same X (0)
    AssertEquals('lbl1 X', 0, lbl1.X);
    AssertEquals('lbl2 X', 0, lbl2.X);
    // Both inputs should start at the same X (widest label width + column gap)
    AssertEquals('Inputs aligned at same X', edit1.X, edit2.X);
    AssertTrue('edit1 X > 0', edit1.X > 0);
    // Inputs expand to fill remaining width
    AssertEquals('edit1 Width', 400 - edit1.X, edit1.Width);
    AssertEquals('edit2 Width', 400 - edit2.X, edit2.Width);
    // Section header spans full width (ColSpan = 2)
    AssertEquals('header X', 0, header.X);
    AssertEquals('header Width spans 400', 400, header.Width);
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestSizeGroup();
var
  win: TFtWindow;
  b1, b2, b3: TFtButton;
  sg: TFtSizeGroup;
begin
  win := TFtWindow.Create(400, 300, 'TestSizeGroupWin');
  try
    b1 := TFtButton.Create(win);
    b1.SetBounds(10, 10, 75, 30);

    b2 := TFtButton.Create(win);
    b2.SetBounds(10, 50, 140, 30);

    b3 := TFtButton.Create(win);
    b3.SetBounds(10, 90, 95, 30);

    sg := TFtSizeGroup.Create(ftsgHorizontal);
    try
      sg.AddWidget(b1);
      sg.AddWidget(b2);
      sg.AddWidget(b3);

      sg.Synchronize();

      // All 3 widgets should be synchronized to the maximum width (140)
      AssertEquals('b1 synchronized width', 140, b1.Width);
      AssertEquals('b2 synchronized width', 140, b2.Width);
      AssertEquals('b3 synchronized width', 140, b3.Width);
    finally
      sg.Free();
    end;
  finally
    win.Free();
  end;
end;

procedure TFtLayoutsTest.TestFlexboxCrushAndRecovery();
var
  vbox: TFtVBox;
  b1, b2, b3: TFtButton;
  sp: TFtSpacer;
  cycle: Integer;
begin
  vbox := TFtVBox.Create(nil);
  try
    vbox.SetBounds(0, 0, 200, 400);
    vbox.Gap := 6;

    b1 := TFtButton.Create(vbox);
    b1.SetBounds(0, 0, 180, 30);
    b1.Text := 'Button 1';

    b2 := TFtButton.Create(vbox);
    b2.SetBounds(0, 0, 180, 30);
    b2.Text := 'Button 2';

    b3 := TFtButton.Create(vbox);
    b3.SetBounds(0, 0, 180, 30);
    b3.Text := 'Button 3';

    sp := TFtSpacer.Create(vbox);

    // Initial layout pass
    vbox.UpdateLayout();
    AssertEquals('Initial b1 height', 30, b1.Height);
    AssertEquals('Initial b2 height', 30, b2.Height);
    AssertEquals('Initial b3 height', 30, b3.Height);

    // Perform multiple crush-and-expand cycles
    for cycle := 1 to 5 do
    begin
      // Crush container down to 1px height
      vbox.Height := 1;
      vbox.UpdateLayout();

      // All buttons should shrink gracefully without negative sizes
      AssertTrue('Crushed b1 height >= 0', b1.Height >= 0);
      AssertTrue('Crushed b2 height >= 0', b2.Height >= 0);
      AssertTrue('Crushed b3 height >= 0', b3.Height >= 0);

      // Restore container back to 400px height
      vbox.Height := 400;
      vbox.UpdateLayout();

      // All buttons must reliably recover to their exact original 30px height
      AssertEquals('Restored b1 height cycle ' + IntToStr(cycle), 30, b1.Height);
      AssertEquals('Restored b2 height cycle ' + IntToStr(cycle), 30, b2.Height);
      AssertEquals('Restored b3 height cycle ' + IntToStr(cycle), 30, b3.Height);
    end;
  finally
    vbox.Free();
  end;
end;

procedure TFtLayoutsTest.TestFloatingBarAnchoringAndReflow();
var
  win: TFtWindow;
  topPill: TFtFloatingBar;
  bottomBar: TFtFloatingBar;
  btn1, btn2: TFtButton;
begin
  win := TFtWindow.Create(800, 600, 'FloatingTestWin');
  try
    // Top floating capsule
    topPill := TFtFloatingBar.Create(win);
    topPill.AnchorMode := ftamTopCenter;
    topPill.MarginY := 20.0;
    topPill.SetBounds(0, 0, 400, 44);
    topPill.UpdateAnchor();

    btn1 := TFtButton.Create(topPill);
    btn1.SetBounds(0, 0, 80, 28);

    // Bottom floating capsule
    bottomBar := TFtFloatingBar.Create(win);
    bottomBar.AnchorMode := ftamBottomCenter;
    bottomBar.MarginY := 24.0;
    bottomBar.SetBounds(0, 0, 360, 48);
    bottomBar.UpdateAnchor();

    btn2 := TFtButton.Create(bottomBar);
    btn2.SetBounds(0, 0, 90, 32);

    // Assert initial layout
    // topPill: X = (800 - 400) / 2 = 200, Y = 20
    AssertEquals('Top pill X', 200, topPill.X);
    AssertEquals('Top pill Y', 20, topPill.Y);
    AssertEquals('Top pill Width', 400, topPill.Width);
    AssertEquals('Top pill Height', 44, topPill.Height);
    AssertEquals('Top pill CornerRadius clamped to half height', 22.0, topPill.GetEffectiveCornerRadius(), 0.01);

    // bottomBar: X = (800 - 360) / 2 = 220, Y = 600 - 48 - 24 = 528
    AssertEquals('Bottom bar X', 220, bottomBar.X);
    AssertEquals('Bottom bar Y', 528, bottomBar.Y);

    // Resize window to 1000x800
    win.Resize(1000, 800, False);

    // Assert auto-reflow / re-centering on resize!
    // topPill: X = (1000 - 400) / 2 = 300, Y = 20
    AssertEquals('Resized Top pill X', 300, topPill.X);
    AssertEquals('Resized Top pill Y', 20, topPill.Y);

    // bottomBar: X = (1000 - 360) / 2 = 320, Y = 800 - 48 - 24 = 728
    AssertEquals('Resized Bottom bar X', 320, bottomBar.X);
    AssertEquals('Resized Bottom bar Y', 728, bottomBar.Y);

    // Test anchor mode change
    topPill.AnchorMode := ftamTopRight;
    topPill.MarginX := 30.0;
    topPill.UpdateAnchor();
    // X = 1000 - 400 - 30 = 570, Y = 20
    AssertEquals('TopRight X', 570, topPill.X);
    AssertEquals('TopRight Y', 20, topPill.Y);
  finally
    win.Free();
  end;
end;

{ ───────────────────────── TFtDialogsTest ───────────────────────────────── }

procedure TFtDialogsTest.TestMessageDialogProperties();
var
  dlg: TFtMessageDialog;
begin
  dlg := TFtMessageDialog.Create('Security Notice', 'Enable 2FA?',
    'Two-factor authentication adds an extra layer of protection.',
    ftmdQuestion, ftmbYesNo);
  try
    AssertEquals('Title', 'Security Notice', dlg.Title);
    AssertEquals('Instruction', 'Enable 2FA?', dlg.Instruction);
    AssertEquals('Message', 'Two-factor authentication adds an extra layer of protection.', dlg.Message);
    AssertEquals('DialogType', Ord(ftmdQuestion), Ord(dlg.DialogType));
    AssertEquals('ButtonsType', Ord(ftmbYesNo), Ord(dlg.ButtonsType));
    AssertEquals('DefaultResult', mrYes, dlg.DefaultResult);
    AssertEquals('CancelResult', mrNo, dlg.CancelResult);
    AssertEquals('VerificationText initially empty', '', dlg.VerificationText);
    AssertFalse('VerificationChecked initially false', dlg.VerificationChecked);
    AssertEquals('Details initially empty', '', dlg.Details);
  finally
    dlg.Free();
  end;
end;

procedure TFtDialogsTest.TestMessageDialogVerificationCheckbox();
var
  dlg: TFtMessageDialog;
begin
  dlg := TFtMessageDialog.Create('Confirm Delete', 'Delete project?',
    'This will remove all associated files.', ftmdWarning, ftmbOkCancel);
  try
    dlg.VerificationText := 'Do not ask me again';
    AssertEquals('VerificationText set', 'Do not ask me again', dlg.VerificationText);

    dlg.VerificationChecked := True;
    AssertTrue('VerificationChecked set true', dlg.VerificationChecked);

    dlg.VerificationChecked := False;
    AssertFalse('VerificationChecked set false', dlg.VerificationChecked);
  finally
    dlg.Free();
  end;
end;

procedure TFtDialogsTest.TestMessageDialogCustomButtons();
var
  dlg: TFtMessageDialog;
begin
  dlg := TFtMessageDialog.Create('Save Changes', 'Save modifications?',
    'You have unsaved changes in your document.', ftmdQuestion, ftmbCustom);
  try
    dlg.ClearButtons();
    dlg.AddButton('Discard', mrNo, False, True);
    dlg.AddButton('Cancel', mrCancel, False, False);
    dlg.AddButton('Save', mrYes, True, False);

    AssertEquals('DefaultResult set by IsDefault button', mrYes, dlg.DefaultResult);
  finally
    dlg.Free();
  end;
end;

procedure TFtDialogsTest.TestMessageDialogDetails();
var
  dlg: TFtMessageDialog;
begin
  dlg := TFtMessageDialog.Create('Crash Report', 'An unhandled exception occurred.',
    'Click details for error diagnostic information.', ftmdError, ftmbOk);
  try
    dlg.Details := 'EAccessViolation at $00451299 in libft.so' + LineEnding + 'Stack trace: frame 0 -> frame 1';
    AssertTrue('Details not empty', dlg.Details <> '');
    AssertEquals('DialogType', Ord(ftmdError), Ord(dlg.DialogType));
  finally
    dlg.Free();
  end;
end;

procedure TFtDialogsTest.TestCheckBoxPreferredSizes();
var
  cb: TFtCheckBox;
begin
  cb := TFtCheckBox.Create(nil);
  try
    AssertEquals('Empty caption preferred width', 26, cb.GetPreferredWidth());
    AssertEquals('Preferred height', 24, cb.GetPreferredHeight());

    cb.Text := 'Do not show again';
    AssertTrue('Caption preferred width > 26', cb.GetPreferredWidth() > 26);
  finally
    cb.Free();
  end;
end;

procedure TFtDialogsTest.TestWidgetTag();
var
  b: TFtButton;
begin
  b := TFtButton.Create(nil);
  try
    b.Tag := 42;
    AssertEquals('Widget Tag', 42, b.Tag);
    b.Tag := mrOk;
    AssertEquals('Widget Tag mrOk', mrOk, b.Tag);
  finally
    b.Free();
  end;
end;

procedure CreateTempFileWithContent(const APath, AContent: string);
var
  fs: TFileStream;
begin
  fs := TFileStream.Create(APath, fmCreate);
  try
    if Length(AContent) > 0 then
      fs.WriteBuffer(AContent[1], Length(AContent));
  finally
    fs.Free();
  end;
end;

procedure TFtDialogsTest.TestFileDialogLayoutAndSidebar();
var
  tmpDir: string;
  dlg: TFtOpenFileDialog;
  compNode, devNode: TFtTreeNode;
  i: Integer;
  foundPdf, foundPas, foundPng, foundDir: Boolean;
begin
  tmpDir := IncludeTrailingPathDelimiter(GetTempDir()) + 'ft_dlg_test_layout';
  ForceDirectories(tmpDir);
  ForceDirectories(tmpDir + '/sub_folder');
  CreateTempFileWithContent(tmpDir + '/doc.pdf', '%PDF-1.4 test');
  CreateTempFileWithContent(tmpDir + '/main.pas', 'unit Main; end.');
  CreateTempFileWithContent(tmpDir + '/photo.png', 'PNGDATA');
  try
    dlg := TFtOpenFileDialog.Create();
    try
      dlg.Directory := tmpDir;
      dlg.BuildUI();

      AssertFalse('Sidebar places tree is borderless', dlg.PlacesTree.DrawFrame);
      AssertFalse('File table is borderless', dlg.FileTable.DrawFrame);
      AssertFalse('Icon view is borderless', dlg.IconView.DrawFrame);
      AssertEquals('PathBar root display name matches filesama', 'Filesystem', dlg.PathBar.RootDisplayName);

      AssertEquals('Four table columns', 4, dlg.FileTable.ColumnCount);
      AssertEquals('Col 0 Name', 'Name', dlg.FileTable.Columns[0].Title);
      AssertEquals('Col 1 Size', 'Size', dlg.FileTable.Columns[1].Title);
      AssertEquals('Col 2 Modified', 'Modified', dlg.FileTable.Columns[2].Title);
      AssertEquals('Col 3 Type', 'Type', dlg.FileTable.Columns[3].Title);

      AssertTrue('Sidebar has Computer and Devices sections', dlg.PlacesTree.Root.ChildCount >= 2);
      compNode := dlg.PlacesTree.Root.Children[0];
      devNode := dlg.PlacesTree.Root.Children[dlg.PlacesTree.Root.ChildCount - 1];
      AssertEquals('First section Computer', 'Computer', compNode.Text);
      AssertTrue('Computer is header', compNode.IsHeader);
      AssertTrue('Computer place node has Icon', compNode.ChildCount > 0);
      AssertNotNull('Place node Icon assigned', compNode.Children[0].Icon);
      AssertNotNull('Place node IconSelected assigned', compNode.Children[0].IconSelected);
      AssertTrue('Place node IconSelected differs from Icon', compNode.Children[0].IconSelected <> compNode.Children[0].Icon);
      AssertEquals('Last section Devices', 'Devices', devNode.Text);
      AssertTrue('Devices is header', devNode.IsHeader);

      AssertEquals('Four entries listed (1 dir + 3 files)', 4, dlg.FileTable.RowCount);
      foundDir := False;
      foundPdf := False;
      foundPas := False;
      foundPng := False;
      for i := 0 to dlg.FileTable.RowCount - 1 do
      begin
        if dlg.FileTable.GetCell(i, 0) = 'sub_folder' then
        begin
          foundDir := True;
          AssertEquals('Dir type desc', 'Folder', dlg.FileTable.GetCell(i, 3));
        end
        else if dlg.FileTable.GetCell(i, 0) = 'doc.pdf' then
        begin
          foundPdf := True;
          AssertEquals('PDF type desc', 'PDF Document', dlg.FileTable.GetCell(i, 3));
        end
        else if dlg.FileTable.GetCell(i, 0) = 'main.pas' then
        begin
          foundPas := True;
          AssertEquals('Pascal type desc', 'Pascal Source', dlg.FileTable.GetCell(i, 3));
        end
        else if dlg.FileTable.GetCell(i, 0) = 'photo.png' then
        begin
          foundPng := True;
          AssertEquals('PNG type desc', 'PNG Image', dlg.FileTable.GetCell(i, 3));
        end;
        AssertNotNull('Row icon assigned for ' + dlg.FileTable.GetCell(i, 0),
          TFtTableRow(dlg.FileTable.Rows[i]).GetCellIcon(0));
      end;
      AssertTrue('Found directory', foundDir);
      AssertTrue('Found PDF', foundPdf);
      AssertTrue('Found Pascal source', foundPas);
      AssertTrue('Found PNG image', foundPng);
    finally
      dlg.Free();
    end;
  finally
    DeleteFile(tmpDir + '/doc.pdf');
    DeleteFile(tmpDir + '/main.pas');
    DeleteFile(tmpDir + '/photo.png');
    RemoveDir(tmpDir + '/sub_folder');
    RemoveDir(tmpDir);
  end;
end;

procedure TFtDialogsTest.TestFileDialogSortingAndFiltering();
var
  tmpDir: string;
  dlg: TFtOpenFileDialog;
begin
  tmpDir := IncludeTrailingPathDelimiter(GetTempDir()) + 'ft_dlg_test_sort';
  ForceDirectories(tmpDir);
  ForceDirectories(tmpDir + '/z_folder');
  CreateTempFileWithContent(tmpDir + '/small.pas', 'a');
  CreateTempFileWithContent(tmpDir + '/medium.pdf', '1234567890');
  CreateTempFileWithContent(tmpDir + '/large.txt', StringOfChar('X', 200));
  try
    dlg := TFtOpenFileDialog.Create();
    try
      dlg.Directory := tmpDir;
      dlg.Filter := 'PDF Documents (*.pdf)|Pascal Sources (*.pas)';
      dlg.BuildUI();

      AssertTrue('Filter combo visible when filter set', dlg.FilterCombo.Visible);
      AssertEquals('All Files appended automatically', 3, dlg.FilterCombo.GetItemCount());

      { Active filter 0: *.pdf + directory }
      AssertEquals('PDF filter shows dir + 1 pdf', 2, dlg.FileTable.RowCount);
      AssertEquals('First row stays directory', 'z_folder', dlg.FileTable.GetCell(0, 0));
      AssertEquals('Second row is pdf', 'medium.pdf', dlg.FileTable.GetCell(1, 0));

      { Switch to filter 1: *.pas }
      dlg.FilterCombo.SelectedIndex := 1;
      AssertEquals('PAS filter shows dir + 1 pas', 2, dlg.FileTable.RowCount);
      AssertEquals('Second row is pas', 'small.pas', dlg.FileTable.GetCell(1, 0));

      { Switch to All Files (*.*) }
      dlg.FilterCombo.SelectedIndex := 2;
      AssertEquals('All files shows dir + 3 files', 4, dlg.FileTable.RowCount);

      { Sort by Size column ascending (folders remain first) }
      dlg.FileTable.OnColumnClick(dlg.FileTable, 1);
      AssertEquals('Folder remains first', 'z_folder', dlg.FileTable.GetCell(0, 0));
      AssertEquals('Smallest file first', 'small.pas', dlg.FileTable.GetCell(1, 0));
      AssertEquals('Medium file second', 'medium.pdf', dlg.FileTable.GetCell(2, 0));
      AssertEquals('Largest file third', 'large.txt', dlg.FileTable.GetCell(3, 0));

      { Toggle Size column descending }
      dlg.FileTable.OnColumnClick(dlg.FileTable, 1);
      AssertEquals('Folder still first on descending', 'z_folder', dlg.FileTable.GetCell(0, 0));
      AssertEquals('Largest file first descending', 'large.txt', dlg.FileTable.GetCell(1, 0));

      { Search entry filters filenames }
      dlg.SearchEntry.Text := 'medium';
      AssertEquals('Search narrows to matching file', 1, dlg.FileTable.RowCount);
      AssertEquals('Matching file shown', 'medium.pdf', dlg.FileTable.GetCell(0, 0));
    finally
      dlg.Free();
    end;
  finally
    DeleteFile(tmpDir + '/small.pas');
    DeleteFile(tmpDir + '/medium.pdf');
    DeleteFile(tmpDir + '/large.txt');
    RemoveDir(tmpDir + '/z_folder');
    RemoveDir(tmpDir);
  end;
end;

procedure TFtDialogsTest.TestFileDialogShortcutsAndViewSwitch();
var
  tmpDir, subDir: string;
  dlg: TFtOpenFileDialog;
begin
  tmpDir := IncludeTrailingPathDelimiter(GetTempDir()) + 'ft_dlg_test_nav';
  subDir := tmpDir + '/nested';
  ForceDirectories(subDir);
  try
    dlg := TFtOpenFileDialog.Create();
    try
      dlg.Directory := tmpDir;
      dlg.BuildUI();

      { View switching }
      dlg.ViewMode := ftdvmGrid;
      AssertTrue('Grid view visible', dlg.IconView.Visible);
      AssertFalse('Table hidden in grid view', dlg.FileTable.Visible);

      dlg.ViewMode := ftdvmList;
      AssertTrue('Table visible in list view', dlg.FileTable.Visible);
      AssertFalse('IconView hidden in list view', dlg.IconView.Visible);

      { Navigate to nested folder }
      dlg.NavigateTo(subDir);
      AssertEquals('Navigated to subDir', subDir, dlg.Directory);

      { When typing inside EntryName, Backspace must NOT navigate back }
      dlg.EntryName.SetFocus();
      dlg.Window.OnWindowKey(Pointer(dlg.Window), $FF08, 1, Pointer(dlg));
      AssertEquals('Backspace in EntryName stays in subDir', subDir, dlg.Directory);

      { When focus is on FileTable (not an entry), Backspace goes back }
      dlg.FileTable.SetFocus();
      dlg.Window.OnWindowKey(Pointer(dlg.Window), $FF08, 1, Pointer(dlg));
      AssertEquals('Backspace in FileTable returns to tmpDir', tmpDir, dlg.Directory);
    finally
      dlg.Free();
    end;
  finally
    RemoveDir(subDir);
    RemoveDir(tmpDir);
  end;
end;

{ ─────────────────── TFtCreativeFoundationsTest ────────────────────────── }

var
  gLastDrawX, gLastDrawY, gLastDrawBtn: Integer;
  gLastWheelX, gLastWheelY, gLastWheelDeltaX, gLastWheelDeltaY: Integer;

procedure TestDrawMouseDownCb(Sender: TFtWidget; X, Y, Button: Integer; UserData: Pointer); cdecl;
begin
  gLastDrawX := X;
  gLastDrawY := Y;
  gLastDrawBtn := Button;
end;

procedure TestDrawWheelCb(Sender: TFtWidget; X, Y, DeltaX, DeltaY: Integer; UserData: Pointer); cdecl;
begin
  gLastWheelX := X;
  gLastWheelY := Y;
  gLastWheelDeltaX := DeltaX;
  gLastWheelDeltaY := DeltaY;
end;

procedure TFtCreativeFoundationsTest.TestCamera2DWorldScreenRoundtrip();
var
  cam: TFtCamera2D;
  origWx, origWy: Double;
  sx, sy, backWx, backWy: Double;
begin
  cam := FtCameraCreate(0.01, 100.0);
  cam.PanX := 120.0;
  cam.PanY := -85.5;
  cam.Zoom := 2.5;

  origWx := 350.25;
  origWy := -140.75;

  cam.WorldToScreen(origWx, origWy, sx, sy);
  cam.ScreenToWorld(sx, sy, backWx, backWy);

  AssertEquals('Camera Roundtrip WldX', Round(origWx * 1000), Round(backWx * 1000));
  AssertEquals('Camera Roundtrip WldY', Round(origWy * 1000), Round(backWy * 1000));
end;

procedure TFtCreativeFoundationsTest.TestCamera2DZoomAtPivot();
var
  cam: TFtCamera2D;
  pivotScrX, pivotScrY: Double;
  worldBeforeX, worldBeforeY: Double;
  worldAfterX, worldAfterY: Double;
begin
  cam := FtCameraCreate(0.01, 100.0);
  cam.PanX := 50.0;
  cam.PanY := 50.0;
  cam.Zoom := 1.0;

  pivotScrX := 400.0;
  pivotScrY := 300.0;

  cam.ScreenToWorld(pivotScrX, pivotScrY, worldBeforeX, worldBeforeY);
  // Zoom in by factor of 3.0 anchored on pivot point
  cam.ZoomAt(pivotScrX, pivotScrY, 3.0);
  cam.ScreenToWorld(pivotScrX, pivotScrY, worldAfterX, worldAfterY);

  AssertEquals('Pivot Zoom preserves WorldX', Round(worldBeforeX * 1000), Round(worldAfterX * 1000));
  AssertEquals('Pivot Zoom preserves WorldY', Round(worldBeforeY * 1000), Round(worldAfterY * 1000));
  AssertEquals('Zoom scale updated', Round(3.0 * 1000), Round(cam.Zoom * 1000));
end;

procedure TFtCreativeFoundationsTest.TestCamera2DFitRect();
var
  cam: TFtCamera2D;
  sx, sy: Double;
begin
  cam := FtCameraCreate(0.01, 100.0);
  // Fit 800x600 world document in 1000x800 view with 50px margin (avail 900x700)
  cam.FitRect(0.0, 0.0, 800.0, 600.0, 1000.0, 800.0, 50.0);

  AssertTrue('Zoom > 0', cam.Zoom > 0.0);
  // Center of document (400, 300) should project to center of view (500, 400)
  cam.WorldToScreen(400.0, 300.0, sx, sy);
  AssertEquals('Document center Screen X', 500, Round(sx));
  AssertEquals('Document center Screen Y', 400, Round(sy));
end;

procedure TFtCreativeFoundationsTest.TestDrawingAreaEvents();
var
  area: TFtDrawingArea;
begin
  area := TFtDrawingArea.Create(nil);
  try
    area.SetBounds(50, 100, 300, 200);
    area.Cursor := FT_CURSOR_CROSSHAIR;
    AssertEquals('DrawingArea cursor', FT_CURSOR_CROSSHAIR, area.GetCursor());

    gLastDrawX := -1;
    gLastDrawY := -1;
    gLastDrawBtn := -1;

    area.OnMouseDown := @TestDrawMouseDownCb;
    // Simulate mouse down at absolute window coords (75, 140) => relative (25, 40)
    area.MouseDown(75, 140, 1);

    AssertEquals('Relative X', 25, gLastDrawX);
    AssertEquals('Relative Y', 40, gLastDrawY);
    AssertEquals('Button', 1, gLastDrawBtn);
  finally
    area.Free();
  end;
end;

procedure TFtCreativeFoundationsTest.TestDrawingAreaMouseWheel();
var
  area: TFtDrawingArea;
begin
  area := TFtDrawingArea.Create(nil);
  try
    area.SetBounds(0, 0, 400, 400);
    gLastWheelDeltaX := 0;
    gLastWheelDeltaY := 0;

    area.OnMouseWheel := @TestDrawWheelCb;

    // Button 4 is Wheel Up (DeltaY = +1)
    area.MouseDown(150, 150, 4);
    AssertEquals('Wheel Up DeltaY', 1, gLastWheelDeltaY);

    // Button 5 is Wheel Down (DeltaY = -1)
    area.MouseDown(150, 150, 5);
    AssertEquals('Wheel Down DeltaY', -1, gLastWheelDeltaY);

    // Button 6 is Wheel Left (DeltaX = -1)
    area.MouseDown(150, 150, 6);
    AssertEquals('Wheel Left DeltaX', -1, gLastWheelDeltaX);

    // Button 7 is Wheel Right (DeltaX = +1)
    area.MouseDown(150, 150, 7);
    AssertEquals('Wheel Right DeltaX', 1, gLastWheelDeltaX);
  finally
    area.Free();
  end;
end;

procedure TFtCreativeFoundationsTest.TestRulerTickingAndUnits();
var
  rH, rV: TFtRuler;
begin
  rH := TFtRuler.Create(nil, ftoHorizontal);
  rV := TFtRuler.Create(nil, ftoVertical);
  try
    AssertEquals('Horizontal ruler orientation', Ord(ftoHorizontal), Ord(rH.Orientation));
    AssertEquals('Vertical ruler orientation', Ord(ftoVertical), Ord(rV.Orientation));

    rH.SetOriginAndScale(150.0, 2.0);
    AssertEquals('Ruler Origin', Round(150.0 * 100), Round(rH.Origin * 100));
    AssertEquals('Ruler Scale', Round(2.0 * 100), Round(rH.Scale * 100));

    rH.PointerPos := 240.0;
    AssertEquals('Ruler PointerPos', Round(240.0 * 100), Round(rH.PointerPos * 100));

    rH.UnitKind := ftruInches;
    AssertEquals('Ruler UnitInches', Ord(ftruInches), Ord(rH.UnitKind));
  finally
    rH.Free();
    rV.Free();
  end;
end;

procedure TFtCreativeFoundationsTest.TestNumberScrubberClampingAndStep();
var
  ns: TFtScrubber;
begin
  ns := TFtScrubber.Create(nil);
  try
    ns.SetRange(0.0, 100.0);
    ns.Step := 5.0;
    ns.Decimals := 1;
    ns.Suffix := '%';

    ns.Value := 50.0;
    AssertEquals('Scrubber initial value', Round(50.0 * 10), Round(ns.Value * 10));

    // Clamping to max
    ns.Value := 150.0;
    AssertEquals('Scrubber clamped to max', Round(100.0 * 10), Round(ns.Value * 10));

    // Clamping to min
    ns.Value := -25.0;
    AssertEquals('Scrubber clamped to min', Round(0.0 * 10), Round(ns.Value * 10));
  finally
    ns.Free();
  end;
end;

procedure TFtCreativeFoundationsTest.TestRulerVerticalRotatedText();
var
  rV: TFtRuler;
  img: TFloriaImage;
  cv: TFtCanvasCPU;
  foundPixel: Boolean;
  x, y: Integer;
  pix: PBgraPixel;
begin
  rV := TFtRuler.Create(nil, ftoVertical);
  img := TFloriaImage.Create(20, 200, fpfBGRA32);
  cv := TFtCanvasCPU.Create(img);
  try
    rV.SetBounds(0, 0, 20, 200);
    rV.SetOriginAndScale(50.0, 1.0);

    // 1. Verify ruler draws without error with rotated text
    rV.Draw(cv);

    // 2. Direct DrawTextRotated invocation on canvas
    cv.DrawTextRotated(14.0, 120.0, '100', 8.0, -90.0, 1.0, 1.0, 1.0);

    // 3. Verify non-zero alpha pixels exist on image
    foundPixel := False;
    for y := 0 to 199 do
      for x := 0 to 19 do
      begin
        pix := PBgraPixel(PByte(img.PixelBuffer) + (y * img.Stride) + (x * 4));
        if pix^.A > 0 then
        begin
          foundPixel := True;
          Break;
        end;
      end;

    AssertTrue('Rotated vertical text rasterized pixels', foundPixel);
  finally
    cv.Free();
    img.Free();
    rV.Free();
  end;
end;

{ TFtKeySymToTextTest }

procedure TFtKeySymToTextTest.TestModifierKeysProduceNoText();
begin
  // 0xFFE1..0xFFEE are the modifier keysyms. Each of these used to yield a
  // fullwidth symbol from the U+FFxx block.
  AssertEquals('Shift_L', '', KeySymToUtf8($FFE1));
  AssertEquals('Shift_R', '', KeySymToUtf8($FFE2));
  AssertEquals('Control_L', '', KeySymToUtf8($FFE3));
  AssertEquals('Control_R', '', KeySymToUtf8($FFE4));
  AssertEquals('Caps_Lock', '', KeySymToUtf8($FFE5));
  AssertEquals('Shift_Lock', '', KeySymToUtf8($FFE6));
  AssertEquals('Meta_L', '', KeySymToUtf8($FFE7));
  AssertEquals('Alt_L', '', KeySymToUtf8($FFE9));
  AssertEquals('Alt_R', '', KeySymToUtf8($FFEA));
  AssertEquals('Super_L', '', KeySymToUtf8($FFEB));
  AssertEquals('Super_R', '', KeySymToUtf8($FFEC));
  AssertEquals('Hyper_L', '', KeySymToUtf8($FFED));
end;

procedure TFtKeySymToTextTest.TestNavigationKeysProduceNoText();
begin
  // 0xFF50..0xFF57 are the cursor block; these used to yield halfwidth katakana.
  AssertEquals('Home', '', KeySymToUtf8($FF50));
  AssertEquals('Left', '', KeySymToUtf8($FF51));
  AssertEquals('Up', '', KeySymToUtf8($FF52));
  AssertEquals('Right', '', KeySymToUtf8($FF53));
  AssertEquals('Down', '', KeySymToUtf8($FF54));
  AssertEquals('Page_Up', '', KeySymToUtf8($FF55));
  AssertEquals('Page_Down', '', KeySymToUtf8($FF56));
  AssertEquals('End', '', KeySymToUtf8($FF57));
  AssertEquals('Begin', '', KeySymToUtf8($FF58));
end;

procedure TFtKeySymToTextTest.TestFunctionKeysProduceNoText();
begin
  AssertEquals('BackSpace', '', KeySymToUtf8($FF08));
  AssertEquals('Tab', '', KeySymToUtf8($FF09));
  AssertEquals('Return', '', KeySymToUtf8($FF0D));
  AssertEquals('Escape', '', KeySymToUtf8($FF1B));
  AssertEquals('Delete', '', KeySymToUtf8($FFFF));
  AssertEquals('Insert', '', KeySymToUtf8($FF63));
  AssertEquals('F1', '', KeySymToUtf8($FFBE));
  AssertEquals('KP_Enter', '', KeySymToUtf8($FF8D));
end;

procedure TFtKeySymToTextTest.TestPrintableAsciiStillWorks();
begin
  AssertEquals('space', ' ', KeySymToUtf8($20));
  AssertEquals('a', 'a', KeySymToUtf8($61));
  AssertEquals('A', 'A', KeySymToUtf8($41));
  AssertEquals('0', '0', KeySymToUtf8($30));
  AssertEquals('tilde', '~', KeySymToUtf8($7E));
end;

procedure TFtKeySymToTextTest.TestLatin1StillWorks();
begin
  // 0xA0..0xFF are Latin-1 and remain valid Unicode code points.
  AssertEquals('eacute', UTF8Encode(WideChar($E9)), KeySymToUtf8($E9));
  AssertEquals('ydiaeresis', UTF8Encode(WideChar($FF)), KeySymToUtf8($FF));
end;

procedure TFtKeySymToTextTest.TestUnicodeKeysymStillWorks();
begin
  // Non-Latin-1 characters arrive as 0x01000000 + codepoint.
  AssertEquals('CJK yi', UTF8Encode(WideChar($4E00)), KeySymToUtf8($01000000 + $4E00));
  AssertEquals('arrow', UTF8Encode(WideChar($2192)), KeySymToUtf8($01000000 + $2192));
end;

procedure TFtKeySymToTextTest.TestLegacyCyrillicKeysyms();
begin
  // A Russian layout on a current server sends LEGACY Cyrillic keysyms, not
  // Unicode ones: verified here with 'setxkbmap ru', where 'q' arrives as 0x06CA.
  // These values are not code points (0x06CA as Unicode is an Arabic letter), so
  // they need the real keysym table.
  if not FtKeysymHasXkbCommon() then
  begin
    Ignore('libxkbcommon not available: legacy script keysyms cannot be mapped');
    Exit;
  end;

  AssertEquals('Cyrillic_shorti -> U+0439', UTF8Encode(WideChar($0439)), KeySymToUtf8($06CA));
  AssertEquals('Cyrillic_tse -> U+0446', UTF8Encode(WideChar($0446)), KeySymToUtf8($06C3));
end;

procedure TFtKeySymToTextTest.TestLegacyGreekKeysyms();
begin
  if not FtKeysymHasXkbCommon() then
  begin
    Ignore('libxkbcommon not available: legacy script keysyms cannot be mapped');
    Exit;
  end;

  AssertEquals('Greek_alpha -> U+03B1', UTF8Encode(WideChar($03B1)), KeySymToUtf8($07E1));
  AssertEquals('Greek_beta -> U+03B2', UTF8Encode(WideChar($03B2)), KeySymToUtf8($07E2));
  // A Greek layout also carries ASCII punctuation on some keys (0x003B is ';'),
  // which must survive unchanged.
  AssertEquals('semicolon on Greek layout', ';', KeySymToUtf8($3B));
end;

procedure TFtKeySymToTextTest.TestKeySymCaseConversion();
begin
  // ASCII letters
  AssertEquals('a -> A', Cardinal($41), KeySymToUpper($61));
  AssertEquals('A -> A', Cardinal($41), KeySymToUpper($41));
  AssertEquals('A -> a', Cardinal($61), KeySymToLower($41));
  AssertEquals('a -> a', Cardinal($61), KeySymToLower($61));

  // Non-letters must not change case
  AssertEquals('1 -> 1 (upper)', Cardinal($31), KeySymToUpper($31));
  AssertEquals('1 -> 1 (lower)', Cardinal($31), KeySymToLower($31));
  AssertEquals('! -> ! (upper)', Cardinal($21), KeySymToUpper($21));
  AssertEquals('! -> ! (lower)', Cardinal($21), KeySymToLower($21));

  // Latin-1 accented letters
  AssertEquals('eacute -> Eacute', Cardinal($C9), KeySymToUpper($E9));
  AssertEquals('Eacute -> eacute', Cardinal($E9), KeySymToLower($C9));
  AssertEquals('adieresis -> Adieresis', Cardinal($C4), KeySymToUpper($E4));
  AssertEquals('Adieresis -> adieresis', Cardinal($E4), KeySymToLower($C4));

  if FtKeysymHasXkbCommon() then
  begin
    // Legacy Cyrillic: Cyrillic_shorti ($06CA) -> Cyrillic_SHORTI ($06EA)
    AssertEquals('Cyrillic_shorti upper', Cardinal($06EA), KeySymToUpper($06CA));
    AssertEquals('Cyrillic_SHORTI lower', Cardinal($06CA), KeySymToLower($06EA));
  end;
end;

procedure TFtKeySymToTextTest.TestTranslateKeySymWithCapsLock();
const
  ShiftMask = 1;
  LockMask = 2;
begin
  // Letter 'a' ($61) / 'A' ($41):
  // 1. No modifiers: lowercase 'a'
  AssertEquals('letter none', Cardinal($61), TranslateKeySym($61, $41, 0));
  // 2. Shift: uppercase 'A'
  AssertEquals('letter shift', Cardinal($41), TranslateKeySym($61, $41, ShiftMask));
  // 3. CapsLock: uppercase 'A'
  AssertEquals('letter capslock', Cardinal($41), TranslateKeySym($61, $41, LockMask));
  // 4. Shift + CapsLock: cancels out to lowercase 'a'
  AssertEquals('letter shift+capslock', Cardinal($61), TranslateKeySym($61, $41, ShiftMask or LockMask));

  // Key with only column 0 symbol (col 1 is 0 or void):
  AssertEquals('single sym letter capslock', Cardinal($41), TranslateKeySym($61, 0, LockMask));
  AssertEquals('single sym letter shift+capslock', Cardinal($61), TranslateKeySym($61, 0, ShiftMask or LockMask));

  // Digit '1' ($31) / '!' ($21): CapsLock must not change numbers to symbols
  // 1. No modifiers: '1'
  AssertEquals('digit none', Cardinal($31), TranslateKeySym($31, $21, 0));
  // 2. Shift: '!'
  AssertEquals('digit shift', Cardinal($21), TranslateKeySym($31, $21, ShiftMask));
  // 3. CapsLock: still '1'
  AssertEquals('digit capslock', Cardinal($31), TranslateKeySym($31, $21, LockMask));
  // 4. Shift + CapsLock: '!'
  AssertEquals('digit shift+capslock', Cardinal($21), TranslateKeySym($31, $21, ShiftMask or LockMask));

  // Punctuation '=' ($3D) / '+' ($2B):
  AssertEquals('punct none', Cardinal($3D), TranslateKeySym($3D, $2B, 0));
  AssertEquals('punct shift', Cardinal($2B), TranslateKeySym($3D, $2B, ShiftMask));
  AssertEquals('punct capslock', Cardinal($3D), TranslateKeySym($3D, $2B, LockMask));
  AssertEquals('punct shift+capslock', Cardinal($2B), TranslateKeySym($3D, $2B, ShiftMask or LockMask));

  // Function / navigation keys: Return ($FF0D), Escape ($FF1B), etc.
  AssertEquals('return none', Cardinal($FF0D), TranslateKeySym($FF0D, 0, 0));
  AssertEquals('return capslock', Cardinal($FF0D), TranslateKeySym($FF0D, 0, LockMask));
  AssertEquals('return shift', Cardinal($FF0D), TranslateKeySym($FF0D, 0, ShiftMask));
  AssertEquals('escape capslock', Cardinal($FF1B), TranslateKeySym($FF1B, 0, LockMask));
end;

procedure TFtKeySymToTextTest.TestEntryInputWithCapsLock();
const
  LockMask = 2;
  ShiftMask = 1;
var
  entry: TFtTextInput;
  sym: Cardinal;
begin
  entry := TFtTextInput.Create(nil);
  try
    // Simulate typing 'h', 'e', 'l', 'l', 'o' with CapsLock active
    sym := TranslateKeySym($68, $48, LockMask);
    entry.KeyDown(sym, LockMask, KeySymToUtf8(sym));

    sym := TranslateKeySym($65, $45, LockMask);
    entry.KeyDown(sym, LockMask, KeySymToUtf8(sym));

    sym := TranslateKeySym($6C, $4C, LockMask);
    entry.KeyDown(sym, LockMask, KeySymToUtf8(sym));

    sym := TranslateKeySym($6C, $4C, LockMask);
    entry.KeyDown(sym, LockMask, KeySymToUtf8(sym));

    sym := TranslateKeySym($6F, $4F, LockMask);
    entry.KeyDown(sym, LockMask, KeySymToUtf8(sym));

    AssertEquals('text typed with CapsLock active must be uppercase', 'HELLO', entry.Text);

    // Simulate typing Shift+'1' with CapsLock active (digit '1')
    sym := TranslateKeySym($31, $21, LockMask or ShiftMask);
    entry.KeyDown(sym, LockMask or ShiftMask, KeySymToUtf8(sym));

    AssertEquals('shift+1 with CapsLock active produces !', 'HELLO!', entry.Text);

    // Simulate typing Shift+'a' with CapsLock active (should produce lowercase 'a')
    sym := TranslateKeySym($61, $41, LockMask or ShiftMask);
    entry.KeyDown(sym, LockMask or ShiftMask, KeySymToUtf8(sym));

    AssertEquals('shift+letter with CapsLock active produces lowercase', 'HELLO!a', entry.Text);
  finally
    entry.Free();
  end;
end;

{ TFtTimerSchedulingTest }

procedure TFtTimerSchedulingTest.TestDeadlineAdvancesFromPreviousDeadline();
begin
  // One fire: the next deadline is one interval after the LAST deadline, not after
  // now. Advancing from now would accumulate the callback's own runtime as drift.
  AssertEquals('advances from the previous deadline', QWord(1100),
               AdvanceTimerDeadline(1000, 1050, 100));
  // Slightly late: still lands on the grid, so the rate stays exact.
  AssertEquals('late fire keeps the grid', QWord(1200),
               AdvanceTimerDeadline(1100, 1180, 100));
end;

procedure TFtTimerSchedulingTest.TestDeadlineResynchronisesWhenFarBehind();
begin
  // Fell a whole interval or more behind (a long stall). Must not fire a burst to
  // catch up; resynchronise from now instead.
  AssertEquals('resync when a full interval behind', QWord(2100),
               AdvanceTimerDeadline(1000, 2000, 100));
  AssertEquals('resync when many intervals behind', QWord(5100),
               AdvanceTimerDeadline(1000, 5000, 100));
end;

procedure TFtTimerSchedulingTest.TestDeadlineDisabledForNonPositiveInterval();
begin
  AssertEquals('zero interval disables', QWord(0), AdvanceTimerDeadline(1000, 1000, 0));
  AssertEquals('negative interval disables', QWord(0), AdvanceTimerDeadline(1000, 1000, -5));
end;

procedure TFtTimerSchedulingTest.TestWaitBudgetIsTheSmallerOfFrameAndTimer();
begin
  // 4ms into a 16ms frame -> 12ms of frame budget left. Timer due in 5ms.
  // The loop must wake for the timer.
  AssertEquals('timer sooner than frame boundary', Int64(5),
               WaitBudgetMs(1004, 1000, 16, 1000, 1009));
  // Timer due in 30ms, frame has 12ms left -> frame wins.
  AssertEquals('frame sooner than timer', Int64(12),
               WaitBudgetMs(1004, 1000, 16, 1000, 1034));
end;

procedure TFtTimerSchedulingTest.TestWaitBudgetBlocksForeverWhenNothingScheduled();
begin
  // No tick, no animation, no timer: the loop should block in poll() until input
  // rather than waking on a schedule. -1 is "infinite" for poll().
  AssertEquals('blocks until input', Int64(-1),
               WaitBudgetMs(5000, 5000, 0, 0, 0));
end;

procedure TFtTimerSchedulingTest.TestWaitBudgetClampsOverrunToZero();
var
  w: Int64;
begin
  // The frame already took longer than its budget: wait 0 so it runs again now.
  // Never negative, which would be an invalid poll() timeout.
  w := WaitBudgetMs(1030, 1000, 16, 0, 0);
  AssertEquals('overrun clamps to zero', Int64(0), w);

  // Same for an overdue timer.
  w := WaitBudgetMs(2000, 2000, 0, 1000, 1500);
  AssertEquals('overdue timer is due now', Int64(0), w);
end;

var
  Application: TTestRunner;

{ TFtWindowBackgroundRadiusTest }

// Draws the theme window background into a transparent buffer and reports the alpha
// at a point. Alpha 0 means nothing was painted there.
function BackgroundAlphaAt(ARadius: Double; AX, AY: Integer): Byte;
const
  W = 120;
  H = 80;
var
  buf: array of Byte;
  canvas: TFtCanvasCPU;
  theme: TFtTheme;
begin
  SetLength(buf, W * H * 4);
  FillChar(buf[0], Length(buf), 0);
  canvas := TFtCanvasCPU.Create(@buf[0], W, H);
  theme := FtGetTheme();
  try
    // Both branches are covered by passing a background colour through the theme;
    // the theme in use may or may not define one, so assert on what was painted.
    theme.DrawWindowBackground(canvas, W, H, 1.0, ARadius);
    Result := buf[(AY * W + AX) * 4 + 3];
  finally
    canvas.Free();
  end;
end;

procedure TFtWindowBackgroundRadiusTest.TestRoundedBackgroundLeavesCornersUnpainted();
const
  RADIUS = 18;
begin
  // Just inside the bounding box but outside the curve: with an 18px radius the
  // point (1,1) is well away from the filled area.
  AssertEquals('corner is transparent with a radius', 0,
               BackgroundAlphaAt(RADIUS, 1, 1));
  AssertEquals('far corner is transparent', 0,
               BackgroundAlphaAt(RADIUS, 118, 78));
  // The middle must still be painted, or "transparent corner" is just "nothing drawn".
  AssertTrue('centre is painted', BackgroundAlphaAt(RADIUS, 60, 40) > 0);
end;

// The theme function being right is not enough: the window paint path has to read
// the style's radius and use it. Without this test, deleting that wiring left the
// suite green.
procedure TFtWindowBackgroundRadiusTest.TestWindowPaintHonoursStyleRadius();
var
  win: TFtWindow;
  w, h: Integer;
  cornerAlpha, centreAlpha: Byte;
begin
  win := FtCreateWindow(120, 80, 'radius-paint-test');
  if win = nil then
    raise EIgnoredTest.Create('no window: cannot test the paint path');
  try
    // Paint once square first, so the corner really holds pixels. A fresh buffer is
    // already zeroed, which would let a missing "rounded implies translucent" rule
    // pass unnoticed: the corner would look transparent for the wrong reason.
    win.InlineStyle := 'background-color: rgba(24, 24, 32, 1.0);';
    win.Repaint();

    w := win.Width;
    h := win.Height;
    AssertTrue('square paint fills the corner first',
               win.PixelBuffer[(1 * w + 1) * 4 + 3] > 0);

    // Now round it and repaint. The corner must be cleared, not merely skipped.
    win.InlineStyle := 'background-color: rgba(24, 24, 32, 1.0); border-radius: 18px;';
    win.Repaint();

    cornerAlpha := win.PixelBuffer[(1 * w + 1) * 4 + 3];
    centreAlpha := win.PixelBuffer[((h div 2) * w + (w div 2)) * 4 + 3];

    AssertEquals('window paint clears the corner', 0, cornerAlpha);
    AssertTrue('window paint fills the centre', centreAlpha > 0);
  finally
    win.Free();
  end;
end;

// The input shape must follow the window's size. It is invisible on screen, so the
// failure mode is subtle: everything past the old width becomes click-through while
// still looking perfectly normal. That is exactly what happened when the EGL window
// class overrode Repaint and skipped the shaping hook.
procedure TFtWindowBackgroundRadiusTest.TestInputShapeFollowsResize();
var
  win: TFtWindow;
  x11: TFtX11Window;
  w0, w1: Integer;
begin
  win := FtCreateWindow(120, 80, 'shape-follows-resize');
  if win = nil then
    raise EIgnoredTest.Create('no window: cannot test the input shape');
  if not (win is TFtX11Window) then
    raise EIgnoredTest.Create('not an X11/EGL window');
  x11 := TFtX11Window(win);
  try
    win.InlineStyle := 'background-color: rgba(24, 24, 32, 1.0); border-radius: 18px;';
    win.Repaint();

    AssertTrue('shape was applied', x11.InputShapeApplied);
    AssertEquals('shape width matches the window', win.Width, x11.InputShapeWidth);

    w0 := win.Width;
    w1 := w0 + 54;
    win.Resize(w1, win.Height);

    AssertEquals('window is wider', w1, win.Width);
    AssertEquals('shape followed the resize', w1, x11.InputShapeWidth);
    AssertEquals('shape height unchanged', win.Height, x11.InputShapeHeight);
  finally
    win.Free();
  end;
end;

// The EGL window class overrides Repaint, so it needs its own shaping hook. This is
// the variant that runs in a real shell: the toolkit enables EGL whenever it is
// available, and a missing hook there left the input shape stuck at the width the
// window had when it was created.
procedure TFtWindowBackgroundRadiusTest.TestEglWindowInputShapeFollowsResize();
var
  win: TFtWindow;
  x11: TFtX11Window;
  w1: Integer;
  eglWasEnabled: Boolean;
begin
  try
    eglWasEnabled := FtEnableEGLBackend(True);
  except
    raise EIgnoredTest.Create('EGL backend cannot be enabled here');
  end;

  try
    if not eglWasEnabled then
      raise EIgnoredTest.Create('EGL unavailable: cannot exercise the EGL paint path');

    win := FtCreateWindow(120, 80, 'egl-shape-follows-resize');
    if win = nil then
      raise EIgnoredTest.Create('no window created');
    try
      if not (win is TFtEGLWindow) then
        raise EIgnoredTest.Create('window is not an EGL window: ' + win.ClassName);
      x11 := TFtX11Window(win);

      win.InlineStyle := 'background-color: rgba(24, 24, 32, 1.0); border-radius: 18px;';
      win.Repaint();
      AssertTrue('shape applied on the EGL path', x11.InputShapeApplied);

      w1 := win.Width + 54;
      win.Resize(w1, win.Height);

      AssertEquals('EGL shape followed the resize', w1, x11.InputShapeWidth);
    finally
      win.Free();
    end;
  finally
    FtEnableEGLBackend(False);
  end;
end;

procedure TFtWindowBackgroundRadiusTest.TestSquareBackgroundCoversCorners();
begin
  // Radius 0 keeps the old behaviour: the whole rectangle is filled, corners included.
  // This is the guard that the rounding change did not alter every other window.
  AssertTrue('corner is painted with no radius', BackgroundAlphaAt(0.0, 1, 1) > 0);
  AssertTrue('centre is painted with no radius', BackgroundAlphaAt(0.0, 60, 40) > 0);
end;

{ TFtPopupDismissTest }

// XCB allocates reply buffers with malloc, so FreeMem would corrupt the heap. The
// backend binds free() the same way for the same reason.
procedure c_free(p: Pointer); cdecl; external 'c' name 'free';

var
  // Counters and flags the cdecl callbacks write to. TFtDrawingMouseEvent is cdecl, so
  // it cannot be a method of the test case.
  GPopupClicks: Integer;
  GPopupDismissals: Integer;
  GGrabHeldDuringDismiss: Boolean;

procedure PopupClickCounter(Sender: TFtWidget; X, Y: Integer; Button: Integer;
  UserData: Pointer); cdecl;
begin
  Inc(GPopupClicks);
end;

procedure PopupDismissCounter(AUserData: Pointer); cdecl;
begin
  Inc(GPopupDismissals);
  // The contract: the grab is released before the handler runs, so a handler that
  // frees the window cannot leave the pointer captured.
  GGrabHeldDuringDismiss := GGrabbedPopupWindow <> nil;
end;

// Sends a synthetic button press to AWindow. Synthetic events are enough here: the
// handler only reads the coordinates, and going through the server exercises the real
// dispatch rather than calling an internal method.
procedure SendButtonPress(AWindow: TFtWindow; AX, AY, AButton: Integer);
var
  ev: xcb_button_press_event_t;
  winId: xcb_window_t;
  reply: Pxcb_get_input_focus_reply_t;
begin
  winId := xcb_window_t(PtrUInt(AWindow.GetNativeHandle()));
  if (winId = 0) or not Assigned(GConnection) then Exit;

  FillChar(ev, SizeOf(ev), 0);
  ev.response_type := XCB_BUTTON_PRESS;
  ev.detail := AButton;
  ev.event := winId;
  ev.event_x := AX;
  ev.event_y := AY;
  ev.same_screen := 1;

  // Send on the toolkit's own connection. A second connection would make this a
  // cross-client delivery, and the event could still be in flight when the pump below
  // runs, which turns the test into a race.
  xcb_send_event(GConnection, 0, winId, XCB_EVENT_MASK_BUTTON_PRESS, PChar(@ev));
  xcb_flush(GConnection);

  // Round-trip before pumping. xcb_poll_for_event only reads what has already arrived,
  // so without this the server may not have queued the synthetic event yet and the pump
  // returns with nothing, which looks exactly like a dispatch bug.
  reply := xcb_get_input_focus_reply(GConnection,
    xcb_get_input_focus(GConnection), nil);
  if reply <> nil then
    c_free(reply);

  FtBackendProcessEvents();
end;

function MakePopup(AWindowType: TFtWindowType): TFtWindow;
begin
  // FtCreateWindow, not TFtWindow.Create: the latter builds the base class, which has no
  // X window behind it, so a synthetic event would have nowhere to go.
  Result := FtCreateWindow(300, 200, 'popup-test', AWindowType);
  Result.Borderless := True;
  Result.Show();
  FtBackendProcessEvents();
end;

procedure TFtPopupDismissTest.TestDismissNotifiesAndReleasesTheGrab();
var
  win: TFtWindow;
begin
  GPopupDismissals := 0;
  win := MakePopup(ftwtPopupMenu);
  try
    win.OnPopupDismiss := @PopupDismissCounter;
    win.GrabPopupInput();
    AssertTrue('the window owns the popup grab', GGrabbedPopupWindow = win);

    win.DismissPopup();
    AssertEquals('the handler ran exactly once', 1, GPopupDismissals);
    AssertTrue('the grab was released', GGrabbedPopupWindow = nil);
  finally
    win.UngrabInput();
    win.Free();
  end;
end;

procedure TFtPopupDismissTest.TestTheHandlerRunsAfterTheGrabIsReleased();
var
  win: TFtWindow;
begin
  GPopupDismissals := 0;
  GGrabHeldDuringDismiss := True;
  win := MakePopup(ftwtPopupMenu);
  try
    win.OnPopupDismiss := @PopupDismissCounter;
    win.GrabPopupInput();
    win.DismissPopup();
    AssertEquals('the handler ran', 1, GPopupDismissals);
    AssertFalse('the grab was already gone when the handler ran',
                GGrabHeldDuringDismiss);
  finally
    win.UngrabInput();
    win.Free();
  end;
end;

procedure TFtPopupDismissTest.TestDestroyingThePopupClearsTheGrabOwner();
var
  win: TFtWindow;
begin
  win := MakePopup(ftwtPopupMenu);
  win.GrabPopupInput();
  AssertTrue('the window owns the grab', GGrabbedPopupWindow = win);

  // A freed window must not stay reachable through the global: the next outside click
  // would call DismissPopup on released memory.
  win.Free();
  AssertTrue('no dangling grab owner after the popup is freed',
             GGrabbedPopupWindow = nil);
end;

procedure TFtPopupDismissTest.TestNonMenuPopupChildReceivesClicks();
var
  win: TFtWindow;
  area: TFtDrawingArea;
begin
  GPopupClicks := 0;
  win := MakePopup(ftwtPopupMenu);
  try
    area := TFtDrawingArea.Create(win);
    area.X := 0;
    area.Y := 0;
    area.Width := 300;
    area.Height := 200;
    area.OnMouseDown := @PopupClickCounter;
    area.Visible := True;
    FtBackendProcessEvents();

    SendButtonPress(win, 40, 40, 1);
    AssertEquals('a popup window whose child is not a menu still dispatches to it',
                 1, GPopupClicks);
  finally
    win.Free();
  end;
end;

procedure TFtPopupDismissTest.TestOutsideClickDismissesANonMenuPopup();
var
  win: TFtWindow;
  area: TFtDrawingArea;
begin
  GPopupDismissals := 0;
  win := MakePopup(ftwtPopupMenu);
  try
    area := TFtDrawingArea.Create(win);
    area.X := 0;
    area.Y := 0;
    area.Width := 300;
    area.Height := 200;
    area.Visible := True;

    win.OnPopupDismiss := @PopupDismissCounter;
    win.GrabPopupInput();
    FtBackendProcessEvents();

    // A press outside the window: the grab reports it here with negative coordinates.
    SendButtonPress(win, -40, -40, 1);
    AssertEquals('the outside click closed the popup', 1, GPopupDismissals);
    AssertTrue('and released the grab', GGrabbedPopupWindow = nil);
  finally
    win.UngrabInput();
    win.Free();
  end;
end;

procedure TFtPopupDismissTest.TestClickInsideANonMenuPopupDoesNotDismiss();
var
  win: TFtWindow;
  area: TFtDrawingArea;
begin
  GPopupDismissals := 0;
  GPopupClicks := 0;
  win := MakePopup(ftwtPopupMenu);
  try
    area := TFtDrawingArea.Create(win);
    area.X := 0;
    area.Y := 0;
    area.Width := 300;
    area.Height := 200;
    area.OnMouseDown := @PopupClickCounter;
    area.Visible := True;

    win.OnPopupDismiss := @PopupDismissCounter;
    win.GrabPopupInput();
    FtBackendProcessEvents();

    SendButtonPress(win, 50, 50, 1);
    AssertEquals('a click inside does not close the popup', 0, GPopupDismissals);
    AssertEquals('and reaches the child widget', 1, GPopupClicks);
  finally
    win.UngrabInput();
    win.Free();
  end;
end;

// A WM-managed window is not viewable when the client asks for it: the map becomes a
// MapRequest, the WM reparents and maps the frame, and only then is the client mapped. A
// popup grab requested at that moment fails with NotViewable, and if that is not handled
// the popup can never be dismissed -- which is exactly what happened to the launcher:
// pressing Super opened it and clicking anywhere outside did nothing.
procedure TFtPopupDismissTest.TestGrabBeforeMappingIsDeferredUntilViewable();
var
  win: TFtWindow;
  waited: Integer;
begin
  win := FtCreateWindow(200, 120, 'grab-before-map', ftwtUtility);
  AssertNotNull('window created', win);
  try
    // Not mapped yet: the grab cannot succeed, and it must not claim to.
    AssertTrue('the window is not visible yet', not win.Visible);
    win.GrabPopupInput();
    AssertTrue('no grab owner is recorded for a window that could not be grabbed',
               GGrabbedPopupWindow = nil);

    // Map it and pump until the map is reported. A window manager sits between the
    // MapWindow request and the client becoming viewable, so this is genuinely
    // asynchronous: one or two event pumps is not enough on a live desktop.
    win.Show();
    waited := 0;
    while (GGrabbedPopupWindow <> win) and (waited < 2000) do
    begin
      FtBackendProcessEvents();
      Sleep(10);
      Inc(waited, 10);
    end;

    AssertTrue('the grab is taken once the window is viewable',
               GGrabbedPopupWindow = win);
  finally
    win.UngrabInput();
    win.Free();
  end;
end;

{ TFtRoundedInputRegionTest }

// Coverage grid for the rectangles: does any rect contain (AX, AY)?
function RectCovers(const ARects: TFtXcbRectArray; AX, AY: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to High(ARects) do
    if (AX >= ARects[i].x) and (AX < ARects[i].x + Integer(ARects[i].width)) and
       (AY >= ARects[i].y) and (AY < ARects[i].y + Integer(ARects[i].height)) then
      Exit(True);
end;

procedure TFtRoundedInputRegionTest.TestNoRadiusProducesNoRects();
var
  rects: TFtXcbRectArray;
begin
  // No radius means no shape at all; the caller shapes the whole window instead.
  rects := FtBuildRoundedInputRects(120, 80, 0.0);
  AssertEquals('no radius gives no rects', 0, Length(rects));

  rects := FtBuildRoundedInputRects(0, 80, 12.0);
  AssertEquals('zero width gives no rects', 0, Length(rects));
end;

procedure TFtRoundedInputRegionTest.TestRectsStayInsideTheWindow();
const
  W = 120;
  H = 80;
  R = 18.0;
var
  rects: TFtXcbRectArray;
  i: Integer;
begin
  rects := FtBuildRoundedInputRects(W, H, R);
  AssertTrue('rects produced', Length(rects) > 0);
  for i := 0 to High(rects) do
  begin
    AssertTrue(Format('rect %d: x >= 0', [i]), rects[i].x >= 0);
    AssertTrue(Format('rect %d: y >= 0', [i]), rects[i].y >= 0);
    AssertTrue(Format('rect %d: inside right edge', [i]),
               rects[i].x + Integer(rects[i].width) <= W);
    AssertTrue(Format('rect %d: inside bottom edge', [i]),
               rects[i].y + Integer(rects[i].height) <= H);
    AssertTrue(Format('rect %d: non-empty', [i]), rects[i].width > 0);
  end;
end;

procedure TFtRoundedInputRegionTest.TestCornersAreExcludedAndCentreIsIncluded();
var
  rects: TFtXcbRectArray;
begin
  rects := FtBuildRoundedInputRects(120, 80, 18.0);

  // The four corners of the bounding box fall outside an 18px radius.
  AssertFalse('top-left excluded', RectCovers(rects, 0, 0));
  AssertFalse('top-right excluded', RectCovers(rects, 119, 0));
  AssertFalse('bottom-left excluded', RectCovers(rects, 0, 79));
  AssertFalse('bottom-right excluded', RectCovers(rects, 119, 79));

  // Everything a shape should keep.
  AssertTrue('centre included', RectCovers(rects, 60, 40));
  AssertTrue('top edge middle included', RectCovers(rects, 60, 0));
  AssertTrue('left edge middle included', RectCovers(rects, 0, 40));
  AssertTrue('just inside the curve included', RectCovers(rects, 12, 12));
end;

procedure TFtRoundedInputRegionTest.TestRadiusIsClampedToHalfTheWindow();
var
  rects: TFtXcbRectArray;
  i: Integer;
begin
  // A radius larger than the window must not produce out-of-range rectangles; it is
  // clamped to half the shorter side, which yields a full ellipse-ish shape.
  rects := FtBuildRoundedInputRects(40, 20, 500.0);
  AssertTrue('clamped radius still produces rects', Length(rects) > 0);
  for i := 0 to High(rects) do
  begin
    AssertTrue(Format('rect %d: x >= 0', [i]), rects[i].x >= 0);
    AssertTrue(Format('rect %d: width fits', [i]),
               rects[i].x + Integer(rects[i].width) <= 40);
    AssertTrue(Format('rect %d: height fits', [i]),
               rects[i].y + Integer(rects[i].height) <= 20);
  end;
  AssertFalse('corner still excluded at the clamp', RectCovers(rects, 0, 0));
  AssertTrue('centre included at the clamp', RectCovers(rects, 20, 10));
end;

procedure TFtRoundedInputRegionTest.TestRoundedAreaIsSmallerThanTheRectangle();
var
  rects: TFtXcbRectArray;
  full: TFtXcbRectArray;
  i, roundedRows, roundedArea, expectedRows: Integer;
begin
  // Sanity: the shape is genuinely cut, not just a full rectangle in disguise.
  // Area is compared row by row, because the middle band is one tall rect.
  full := FtBuildRoundedInputRects(120, 80, 1.0);
  rects := FtBuildRoundedInputRects(120, 80, 18.0);

  roundedArea := 0;
  for i := 0 to High(rects) do
    Inc(roundedArea, Integer(rects[i].width) * Integer(rects[i].height));
  roundedRows := Length(rects);

  AssertTrue('rounded shape is smaller than the full rectangle',
             roundedArea < 120 * 80);
  // 2 * radius row rects + 1 middle strip.
  expectedRows := (2 * 18) + 1;
  AssertEquals('one rect per corner row plus the middle strip',
               expectedRows, roundedRows);
  AssertTrue('the full-radius case is a single row per line or fewer',
             Length(full) <= 80);
end;

// The focus ring used to paint a static accent outline around every focused widget.
// It now draws nothing, and focus is expressed by a `:focus` style rule instead.
procedure TFtWindowBackgroundRadiusTest.TestFocusRingDrawsNothing();
const
  W = 60;
  H = 30;
var
  buf: array of Byte;
  canvas: TFtCanvasCPU;
  theme: TFtTheme;
  i: Integer;
  painted: Boolean;
begin
  SetLength(buf, W * H * 4);
  FillChar(buf[0], Length(buf), 0);
  canvas := TFtCanvasCPU.Create(@buf[0], W, H);
  theme := FtGetTheme();
  try
    theme.DrawFocusRing(canvas, 10, 5, 40, 20, 6.0);

    painted := False;
    for i := 3 to (W * H * 4) - 1 do
      if (i mod 4 = 3) and (buf[i] <> 0) then
      begin
        painted := True;
        Break;
      end;

    AssertFalse('the focus ring paints nothing', painted);
  finally
    canvas.Free();
  end;
end;

// The replacement for the ring: a widget can style itself on focus. This is the
// mechanism the panels use, so it has to keep working.
procedure TFtWindowBackgroundRadiusTest.TestFocusPseudoClassAppliesStyle();
var
  b: TFtButton;
  normalStyle, focusedStyle: TFtWidgetStyle;
  rBefore, rAfter: Double;
begin
  // Inline CSS is a declaration list, so a `:focus` rule has to live in a stylesheet.
  // That is the supported way to replace the removed focus ring.
  if not FtLoadStyleSheetString(
    'button.focusable-test { background-color: rgba(10, 20, 30, 1.0); } ' +
    'button.focusable-test:focus { background-color: rgba(200, 10, 10, 1.0); }') then
    raise EIgnoredTest.Create('stylesheet failed to load');

  b := TFtButton.Create(nil);
  try
    // No inline style here: inline declarations are merged last and would override
    // the :focus rule, which is what made the first version of this test fail.
    b.StyleClass := 'focusable-test';
    b.InvalidateStyle();

    normalStyle := b.GetResolvedStyle();
    rBefore := normalStyle.BgColor.R;
    b.GotFocus();
    focusedStyle := b.GetResolvedStyle();
    rAfter := focusedStyle.BgColor.R;

    // The stylesheet below is loaded by the suite's setup for this class.
    AssertTrue('the :focus rule changed the resolved background',
               Abs(rAfter - rBefore) > 0.01);
    AssertTrue('the focused colour came from the :focus rule', rAfter > 0.5);
  finally
    b.Free();
  end;
end;

{ TFtXdndTest }

procedure TFtXdndTest.HandleTestTabClose(Sender: TObject; TabIndex: Integer; var CanClose: Boolean);
begin
  FCancelTabCloseCalled := True;
  CanClose := False;
end;

procedure TFtXdndTest.TestUriListParseAndBuild();
var
  raw, built: string;
  parsed: TXdndStringArray;
begin
  raw := '# comment line' + #13#10 +
         'file:///home/user/My%20Docs/notes%20%231.txt' + #13#10 +
         '' + #10 +
         'file://localhost/tmp/alpha' + #10;
  parsed := FtXdndParseUriList(raw);
  AssertEquals('Parsed 2 local paths from URI list', 2, Length(parsed));
  AssertEquals('Decoded spaces and #', '/home/user/My Docs/notes #1.txt', parsed[0]);
  AssertEquals('Decoded file://localhost/', '/tmp/alpha', parsed[1]);

  built := FtXdndBuildUriList(['/tmp/a b.txt', '/var/log/test']);
  AssertTrue('Built URI list encodes spaces', Pos('file:///tmp/a%20b.txt'#13#10, built) > 0);
  AssertTrue('Built URI list includes second item', Pos('file:///var/log/test'#13#10, built) > 0);
end;

procedure TFtXdndTest.TestMimeAndModifierActions();
begin
  AssertTrue('Detects text/uri-list', FtXdndHasUriMime('text/plain'#10'text/uri-list'#10));
  AssertFalse('Does not match partial uri string', FtXdndHasUriMime('text/uri-list-extra'));
  AssertTrue('Detects utf8 text mime', FtXdndHasTextMime('text/plain;charset=utf-8'#10));

  AssertEquals('Alt forces Ask', FT_DROP_ACTION_ASK,
    FtXdndResolveActionFromModifiers(FT_KEY_MOD_ALT, FT_DROP_ACTION_COPY));
  AssertEquals('Ctrl forces Copy', FT_DROP_ACTION_COPY,
    FtXdndResolveActionFromModifiers(FT_KEY_MOD_CONTROL, FT_DROP_ACTION_MOVE));
  AssertEquals('Shift forces Move', FT_DROP_ACTION_MOVE,
    FtXdndResolveActionFromModifiers(FT_KEY_MOD_SHIFT, FT_DROP_ACTION_COPY));
  AssertEquals('Ctrl+Shift chooses Link', FT_DROP_ACTION_LINK,
    FtXdndResolveActionFromModifiers(FT_KEY_MOD_CONTROL or FT_KEY_MOD_SHIFT, FT_DROP_ACTION_COPY));
end;

procedure TFtXdndTest.TestWidgetHitTestAndDropHighlight();
var
  tbl: TFtTable;
  iv: TFtIconView;
  pb: TFtPathBar;
  tv: TFtTreeView;
  n1, n2: TFtTreeNode;
  inArrow: Boolean;
begin
  tbl := TFtTable.Create(nil);
  try
    tbl.X := 0; tbl.Y := 0; tbl.Width := 400; tbl.Height := 200;
    tbl.AddColumn('Name', 200);
    tbl.AddRow(['alpha']);
    tbl.AddRow(['beta']);
    AssertEquals('Table hits row 0', 0, tbl.ItemAtPosition(20, Round(tbl.HeaderHeight) + 5));
    tbl.DropHighlightRow := 1;
    AssertEquals('DropHighlightRow set', 1, tbl.DropHighlightRow);
  finally
    tbl.Free();
  end;

  iv := TFtIconView.Create(nil);
  try
    iv.X := 0; iv.Y := 0; iv.Width := 400; iv.Height := 240;
    iv.AddItem('one', nil);
    iv.AddItem('two', nil);
    AssertEquals('IconView hits item 0', 0, iv.ItemAtPosition(30, 30));
    iv.DropHighlightIndex := 1;
    AssertEquals('IconView DropHighlightIndex set', 1, iv.DropHighlightIndex);
  finally
    iv.Free();
  end;

  pb := TFtPathBar.Create(nil, '/home/user/docs');
  try
    pb.X := 0; pb.Y := 0; pb.Width := 500; pb.Height := 30;
    AssertTrue('PathBar has >= 3 segments', pb.GetSegmentCount() >= 3);
    AssertEquals('Root segment path is /', '/', pb.GetSegmentPath(0));
    pb.DropHighlightSegment := 1;
    AssertEquals('PathBar DropHighlightSegment set', 1, pb.DropHighlightSegment);
  finally
    pb.Free();
  end;

  tv := TFtTreeView.Create(nil);
  try
    tv.X := 0; tv.Y := 0; tv.Width := 200; tv.Height := 200;
    n1 := tv.AddNode('Home');
    n2 := tv.AddNode('Trash');
    tv.RebuildVisibleNodes();
    AssertSame('TreeView NodeAtPosition hits n1', n1, tv.NodeAtPosition(Round(tv.PaddingY) + 5, inArrow));
    tv.DropHighlightNode := n2;
    AssertSame('TreeView DropHighlightNode set', n2, tv.DropHighlightNode);
  finally
    tv.Free();
  end;
end;

procedure TFtXdndTest.TestNotebookOnTabCloseCancel();
var
  nb: TFtNotebook;
  cx, cy, cw, ch: Double;
begin
  nb := TFtNotebook.Create(nil);
  try
    nb.X := 0; nb.Y := 0; nb.Width := 400; nb.Height := 120;
    nb.AddTab('Tab1', True);
    nb.AddTab('Tab2', True);
    FCancelTabCloseCalled := False;
    nb.OnTabClose := @HandleTestTabClose;

    AssertTrue('Close button rect found', nb.GetCloseButtonRect(1, cx, cy, cw, ch));
    nb.MouseDown(Round(cx + cw * 0.5), Round(cy + ch * 0.5), 1);
    nb.MouseUp(Round(cx + cw * 0.5), Round(cy + ch * 0.5), 1);

    AssertTrue('OnTabClose fired', FCancelTabCloseCalled);
    AssertEquals('Tab removal prevented when CanClose=False', 2, nb.PageCount);
    nb.DropHighlightIndex := 0;
    AssertEquals('Notebook DropHighlightIndex stored', 0, nb.DropHighlightIndex);
  finally
    nb.Free();
  end;
end;

{ TFtMenuDisabledTest }

procedure TFtMenuDisabledTest.TestDisabledMenuColorDiffersInLightAndDark();
var
  theme: TFtTheme;
  savedDm: Boolean;
  nrm, dis: TFtRgbColor;
begin
  theme := FtGetTheme();
  savedDm := theme.DarkMode;
  try
    theme.DarkMode := False;
    nrm := theme.GetMenuTextColor();
    dis := theme.GetMenuDisabledTextColor();
    AssertTrue('Light disabled menu text differs from normal menu text',
      (Abs(nrm.R - dis.R) > 0.05) or (Abs(nrm.G - dis.G) > 0.05) or (Abs(nrm.B - dis.B) > 0.05));

    theme.DarkMode := True;
    nrm := theme.GetMenuTextColor();
    dis := theme.GetMenuDisabledTextColor();
    AssertTrue('Dark disabled menu text differs from normal menu text',
      (Abs(nrm.R - dis.R) > 0.05) or (Abs(nrm.G - dis.G) > 0.05) or (Abs(nrm.B - dis.B) > 0.05));
  finally
    theme.DarkMode := savedDm;
  end;
end;

procedure TFtMenuDisabledTest.TestDisabledMenuFallbackWithoutDisabledRule();
var
  savedTheme: string;
  theme: TFtTheme;
  savedDm: Boolean;
  nrm, dis: TFtRgbColor;
begin
  theme := FtGetTheme();
  savedTheme := FtGetThemeName();
  savedDm := theme.DarkMode;
  try
    FtGetStyleSheet().LoadFromString(
      'menu { background-color: #ffffff; color: #111111; }' + LineEnding +
      'menu.dark { background-color: #202020; color: #eeeeee; }'
    );
    theme.DarkMode := False;
    nrm := theme.GetMenuTextColor();
    dis := theme.GetMenuDisabledTextColor();
    AssertTrue('Light disabled menu falls back to grey even without menu:disabled CSS rule',
      (Abs(nrm.R - dis.R) > 0.1) and (dis.R > 0.4));

    theme.DarkMode := True;
    nrm := theme.GetMenuTextColor();
    dis := theme.GetMenuDisabledTextColor();
    AssertTrue('Dark disabled menu falls back to grey even without menu.dark:disabled CSS rule',
      (Abs(nrm.R - dis.R) > 0.1) and (dis.R < 0.6));
  finally
    theme.DarkMode := savedDm;
    FtThemeManager().SetTheme(savedTheme);
  end;
end;

procedure TFtMenuDisabledTest.TestMenuItemSetEnabledWorks();
var
  popup: TFtContextMenu;
  mi: TFtMenuItem;
begin
  popup := TFtContextMenu.Create(nil);
  try
    mi := popup.AddItem('Action');
    AssertTrue('Menu item starts enabled', mi.Enabled);
    mi.Enabled := False;
    AssertFalse('Menu item becomes disabled', mi.Enabled);
    mi.Enabled := True;
    AssertTrue('Menu item re-enables cleanly', mi.Enabled);
  finally
    popup.Free();
  end;
end;


begin
  Application := TTestRunner.Create(nil);
  try
    RegisterTest(TFtCreativeFoundationsTest);
    RegisterTest(TFtDialogsTest);
    RegisterTest(TFtLayoutsTest);
    RegisterTest(TFtIconsTest);
    RegisterTest(TFtCssTest);
    RegisterTest(TFtSvgTest);
    RegisterTest(TFtDesktopWidgetsTest);
    RegisterTest(TFtEGLBackendTest);
    RegisterTest(TFtWindowModalTest);
    RegisterTest(TFtKeySymToTextTest);
    RegisterTest(TFtTimerSchedulingTest);
    RegisterTest(TFtCanvasAndShapingTest);
    RegisterTest(TFtWindowBackgroundRadiusTest);
    RegisterTest(TFtRoundedInputRegionTest);
    RegisterTest(TFtPopupDismissTest);
    RegisterTest(TFtXdndTest);
    RegisterTest(TFtMenuDisabledTest);
    Application.Initialize;
    Application.Run;
  finally
    Application.Free;
  end;
end.
