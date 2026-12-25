unit criadorcenas_main;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses
  Classes, SysUtils, StrUtils, fpjson, Math, Forms, Controls, Graphics, StdCtrls, ExtCtrls,
  ComCtrls, Dialogs, Menus,
  ea_geometria, ea_visual3d, ea_config_ui, ea_workflow,
  ea_pacote, cena_projeto;

type
  TCenaMainForm = class(TForm)
  private
    FCena: TCenaProject;
    FTaskId, FExecutionId, FCurrentFile: string;
    FRenderedFiles: TStringList;
    procedure ReturnTaskClick(Sender: TObject);
    procedure ReceiveTask(const FileName: string);
    FViewport: TEAViewport3D;
    FRenderBox: TPaintBox;
    FRenderPixels: array of LongWord;
    FRenderW, FRenderH: Integer;
    FPages: TPageControl;
    FCamList, FLightList: TListBox;
    FHourEdit, FNorthEdit: TEdit;
    FAtmCombo: TComboBox;
    FStatusLabel: TLabel;
    procedure BuildMenus;
    procedure BuildUI;
    procedure RefreshLists;
    procedure PaintRenderBox(Sender: TObject);
    procedure ImportMaqueteClick(Sender: TObject);
    procedure ImportLightsClick(Sender: TObject);
    procedure SaveSceneClick(Sender: TObject);
    procedure OpenSceneClick(Sender: TObject);
    procedure RenderPreviewClick(Sender: TObject);
    procedure ExportPNGClick(Sender: TObject);
    procedure ExportSequenceClick(Sender: TObject);
    procedure DayPresetClick(Sender: TObject);
    procedure NightPresetClick(Sender: TObject);
    procedure AddCamFromViewClick(Sender: TObject);
    procedure UndoClick(Sender: TObject);
    procedure RedoClick(Sender: TObject);
    procedure SetupClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  CenaMainForm: TCenaMainForm;

implementation

constructor TCenaMainForm.Create(AOwner: TComponent);
var
  TaskPkg: string;
begin
  inherited CreateNew(AOwner, 1);
  FCena := TCenaProject.Create;
  FRenderedFiles := TStringList.Create;
  FRenderW := 320;
  FRenderH := 200;
  Caption := 'Criador de Cenas Realistas — EngenhariaArquitetura';
  Width := 1220;
  Height := 760;
  Position := poScreenCenter;
  Font.Name := {$IFDEF WINDOWS}'Segoe UI'{$ELSE}'Sans'{$ENDIF};
  Font.Size := 10;
  Color := RGBToColor(244, 246, 250);

  BuildMenus;
  BuildUI;
  FCena.LoadDemoScene;
  FViewport.Mesh.Assign(FCena.SceneMesh);
  FViewport.FitToMesh;
  RefreshLists;

  TaskPkg := WFArg('--task-pkg');
  if TaskPkg <> '' then
    try ReceiveTask(TaskPkg);
    except on E: Exception do ShowMessage('Tarefa rejeitada: ' + E.Message); end;
end;

procedure TCenaMainForm.ReceiveTask(const FileName: string);
var
  Pkg: TEAPackageManifest;
  P, Entry: TJSONObject;
  Inputs: TJSONArray;
  I: Integer;
  InputPath, Hash, SceneFile, MaqueteFile: string;
  Temp, Previous: TCenaProject;
begin
  SceneFile := '';
  MaqueteFile := '';
  Pkg := TEAPackageManifest.Create;
  try
    Pkg.LoadFromFile(FileName);
    if Pkg.PackageType <> EA_PKG_TAREFA then
      raise Exception.Create('Pacote não é uma tarefa');
    P := Pkg.Payload;
    if P = nil then raise Exception.Create('Tarefa sem conteúdo');
    if P.Get('aplicativo', '') <> 'CriadorCenas' then
      raise Exception.Create('Tarefa destinada a outro aplicativo');
    if Trim(P.Get('task_id', '')) = '' then
      raise Exception.Create('Tarefa sem identificação');
    Inputs := P.Get('entradas', TJSONArray(nil));
    if Inputs <> nil then
      for I := 0 to Inputs.Count - 1 do
      begin
        Entry := Inputs.Objects[I];
        InputPath := Entry.Get('arquivo', '');
        Hash := Entry.Get('hash', '');
        if not FileExists(InputPath) then
          raise Exception.Create('Insumo não encontrado: ' + InputPath);
        if (Hash = '') or not SameText(EASHA256File(InputPath), Hash) then
          raise Exception.Create('Integridade do insumo não confirmada: ' + InputPath);
        if AnsiEndsText('.cena.json', InputPath) then
        begin
          if SceneFile <> '' then raise Exception.Create('Mais de uma cena de entrada');
          SceneFile := InputPath;
        end
        else if AnsiEndsText('.maquete.pkg.json', InputPath) then
        begin
          if MaqueteFile <> '' then raise Exception.Create('Mais de uma maquete de entrada');
          MaqueteFile := InputPath;
        end;
      end;
    if (SceneFile <> '') and (MaqueteFile <> '') then
      raise Exception.Create('Cena e maquete simultâneas exigem importação manual');
    if (SceneFile <> '') or (MaqueteFile <> '') then
    begin
      Temp := TCenaProject.Create;
      try
        if SceneFile <> '' then Temp.LoadSceneFile(SceneFile)
        else Temp.ImportMaquetePackage(MaqueteFile, True);
        Previous := FCena;
        FCena := Temp;
        Temp := Previous;
        FViewport.Mesh.Assign(FCena.SceneMesh);
        FViewport.FitToMesh;
        RefreshLists;
      finally Temp.Free; end;
    end;
    FRenderedFiles.Clear;
    FCurrentFile := '';
    FTaskId := P.Get('task_id', '');
    FExecutionId := P.Get('execution_id', '');
    FStatusLabel.Caption := 'Tarefa validada: ' + FTaskId;
  finally Pkg.Free; end;
end;

destructor TCenaMainForm.Destroy;
begin
  FRenderedFiles.Free;
  FCena.Free;
  inherited Destroy;
end;

procedure TCenaMainForm.BuildMenus;
var
  M: TMainMenu;
  TopMenu: TMenuItem;
  procedure Add(P: TMenuItem; const Cap: string; Ev: TNotifyEvent);
  var It: TMenuItem;
  begin It := TMenuItem.Create(M); It.Caption := Cap; It.OnClick := Ev; P.Add(It); end;
begin
  M := TMainMenu.Create(Self); Menu := M;
  TopMenu := TMenuItem.Create(M); TopMenu.Caption := '&Arquivo'; M.Items.Add(TopMenu);
  Add(TopMenu, 'Importar Maquete 3D (.maquete.pkg.json)...', @ImportMaqueteClick);
  Add(TopMenu, 'Importar Iluminação do Elétrica 3D...', @ImportLightsClick);
  Add(TopMenu, '-', nil);
  Add(TopMenu, 'Abrir Cena (.cena.json)...', @OpenSceneClick);
  Add(TopMenu, 'Salvar Cena...', @SaveSceneClick);
  Add(TopMenu, 'Gerar retorno ao Planejador...', @ReturnTaskClick);
  TopMenu := TMenuItem.Create(M); TopMenu.Caption := '&Editar'; M.Items.Add(TopMenu);
  Add(TopMenu, 'Desfazer', @UndoClick);
  Add(TopMenu, 'Refazer', @RedoClick);
  TopMenu := TMenuItem.Create(M); TopMenu.Caption := '&Renderizar'; M.Items.Add(TopMenu);
  Add(TopMenu, 'Prévia Raytracer', @RenderPreviewClick);
  Add(TopMenu, 'Exportar Imagem PNG...', @ExportPNGClick);
  Add(TopMenu, 'Exportar Sequência de Quadros (Vídeo)...', @ExportSequenceClick);
  TopMenu := TMenuItem.Create(M); TopMenu.Caption := '&Setup'; M.Items.Add(TopMenu);
  Add(TopMenu, 'Configurações compartilhadas...', @SetupClick);
end;

procedure TCenaMainForm.BuildUI;
var
  Header, Footer, LeftP, RightP, Bar: TPanel;
  L: TLabel;
  B: TButton;
  TabView, TabRender: TTabSheet;
begin
  Header := TPanel.Create(Self); Header.Parent := Self; Header.Align := alTop; Header.Height := 48;
  Header.BevelOuter := bvNone; Header.Color := RGBToColor(15, 23, 42);
  L := TLabel.Create(Self); L.Parent := Header; L.SetBounds(16, 12, 520, 26);
  L.Caption := 'CRIADOR DE CENAS REALISTAS  |  Câmeras, Iluminação e Render';
  L.Font.Color := clWhite; L.Font.Style := [fsBold];

  Footer := TPanel.Create(Self); Footer.Parent := Self; Footer.Align := alBottom; Footer.Height := 30;
  Footer.BevelOuter := bvNone; Footer.Color := RGBToColor(226, 232, 240);
  FStatusLabel := TLabel.Create(Self); FStatusLabel.Parent := Footer; FStatusLabel.Align := alClient;
  FStatusLabel.BorderSpacing.Left := 12; FStatusLabel.BorderSpacing.Top := 6;
  FStatusLabel.Caption := 'Cena pronta.';

  LeftP := TPanel.Create(Self); LeftP.Parent := Self; LeftP.Align := alLeft; LeftP.Width := 240;
  LeftP.BevelOuter := bvNone; LeftP.Color := clWhite;
  L := TLabel.Create(Self); L.Parent := LeftP; L.Align := alTop; L.Height := 24; L.Caption := ' Câmeras'; L.Font.Style := [fsBold];
  FCamList := TListBox.Create(Self); FCamList.Parent := LeftP; FCamList.Align := alTop; FCamList.Height := 160;
  B := TButton.Create(Self); B.Parent := LeftP; B.Align := alTop; B.Height := 30;
  B.Caption := 'Salvar câmera da vista atual'; B.OnClick := @AddCamFromViewClick;
  L := TLabel.Create(Self); L.Parent := LeftP; L.Align := alTop; L.Height := 24; L.Caption := ' Luzes Artificiais'; L.Font.Style := [fsBold];
  FLightList := TListBox.Create(Self); FLightList.Parent := LeftP; FLightList.Align := alClient;

  RightP := TPanel.Create(Self); RightP.Parent := Self; RightP.Align := alRight; RightP.Width := 250;
  RightP.BevelOuter := bvNone; RightP.Color := clWhite;
  L := TLabel.Create(Self); L.Parent := RightP; L.SetBounds(12, 12, 220, 22); L.Caption := 'Hora do Sol (0..24 h):';
  FHourEdit := TEdit.Create(Self); FHourEdit.Parent := RightP; FHourEdit.SetBounds(12, 36, 100, 28); FHourEdit.Text := '14.5';
  L := TLabel.Create(Self); L.Parent := RightP; L.SetBounds(12, 74, 220, 22); L.Caption := 'Orientação Norte (graus):';
  FNorthEdit := TEdit.Create(Self); FNorthEdit.Parent := RightP; FNorthEdit.SetBounds(12, 98, 100, 28); FNorthEdit.Text := '0';
  L := TLabel.Create(Self); L.Parent := RightP; L.SetBounds(12, 136, 220, 22); L.Caption := 'Atmosfera:';
  FAtmCombo := TComboBox.Create(Self); FAtmCombo.Parent := RightP; FAtmCombo.SetBounds(12, 160, 220, 28);
  FAtmCombo.Style := csDropDownList;
  FAtmCombo.Items.Add('Céu Limpo'); FAtmCombo.Items.Add('Neblina'); FAtmCombo.Items.Add('Chuva');
  FAtmCombo.ItemIndex := 0;
  B := TButton.Create(Self); B.Parent := RightP; B.SetBounds(12, 206, 104, 30); B.Caption := 'Cena Diurna'; B.OnClick := @DayPresetClick;
  B := TButton.Create(Self); B.Parent := RightP; B.SetBounds(124, 206, 108, 30); B.Caption := 'Cena Noturna'; B.OnClick := @NightPresetClick;
  B := TButton.Create(Self); B.Parent := RightP; B.SetBounds(12, 250, 220, 34); B.Caption := 'Renderizar Prévia'; B.OnClick := @RenderPreviewClick;
  B := TButton.Create(Self); B.Parent := RightP; B.SetBounds(12, 294, 220, 34); B.Caption := 'Exportar Imagem PNG...'; B.OnClick := @ExportPNGClick;

  FPages := TPageControl.Create(Self); FPages.Parent := Self; FPages.Align := alClient;
  TabView := TTabSheet.Create(FPages); TabView.PageControl := FPages; TabView.Caption := 'Navegação Interativa 3D';
  Bar := TPanel.Create(TabView); Bar.Parent := TabView; Bar.Align := alTop; Bar.Height := 38; Bar.BevelOuter := bvNone;
  B := TButton.Create(Bar); B.Parent := Bar; B.SetBounds(8, 4, 140, 30); B.Caption := 'Importar Maquete'; B.OnClick := @ImportMaqueteClick;
  B := TButton.Create(Bar); B.Parent := Bar; B.SetBounds(154, 4, 140, 30); B.Caption := 'Exportar Sequência'; B.OnClick := @ExportSequenceClick;
  FViewport := TEAViewport3D.Create(TabView); FViewport.Parent := TabView; FViewport.Align := alClient;

  TabRender := TTabSheet.Create(FPages); TabRender.PageControl := FPages; TabRender.Caption := 'Render Final (Raytracer)';
  FRenderBox := TPaintBox.Create(TabRender); FRenderBox.Parent := TabRender; FRenderBox.Align := alClient;
  FRenderBox.OnPaint := @PaintRenderBox;
end;

procedure TCenaMainForm.RefreshLists;
var I: Integer;
begin
  FCamList.Items.Clear;
  for I := 0 to High(FCena.Cameras) do FCamList.Items.Add(FCena.Cameras[I].Name);
  FLightList.Items.Clear;
  for I := 0 to High(FCena.Lights) do FLightList.Items.Add(Format('%s (%.0f W)', [FCena.Lights[I].Name, FCena.Lights[I].PowerWatts]));
  FHourEdit.Text := FloatToStr(FCena.HourOfDay);
  FNorthEdit.Text := FloatToStr(FCena.NorthDeg);
end;

procedure TCenaMainForm.PaintRenderBox(Sender: TObject);
var
  X, Y, SX, SY, CellW, CellH: Integer;
  C: LongWord;
begin
  FRenderBox.Canvas.Brush.Color := RGBToColor(15, 23, 42);
  FRenderBox.Canvas.FillRect(0, 0, FRenderBox.Width, FRenderBox.Height);
  if Length(FRenderPixels) < FRenderW * FRenderH then
  begin
    FRenderBox.Canvas.Font.Color := clWhite;
    FRenderBox.Canvas.TextOut(24, 24, 'Clique em "Renderizar Prévia" para gerar a imagem fotorrealista.');
    Exit;
  end;
  CellW := Max(1, (FRenderBox.Width - 20) div FRenderW);
  CellH := Max(1, (FRenderBox.Height - 20) div FRenderH);
  for Y := 0 to FRenderH - 1 do
    for X := 0 to FRenderW - 1 do
    begin
      C := FRenderPixels[Y * FRenderW + X];
      FRenderBox.Canvas.Brush.Color := RGBToColor((C shr 16) and $FF, (C shr 8) and $FF, C and $FF);
      SX := 10 + X * CellW;
      SY := 10 + Y * CellH;
      FRenderBox.Canvas.FillRect(SX, SY, SX + CellW, SY + CellH);
    end;
end;

procedure TCenaMainForm.RenderPreviewClick(Sender: TObject);
var
  Eye, Target: TEAVec3;
  FOV: Double;
  Idx: Integer;
begin
  FCena.HourOfDay := StrToFloatDef(FHourEdit.Text, 14.5);
  FCena.NorthDeg := StrToFloatDef(FNorthEdit.Text, 0.0);
  FCena.Atmosphere := TCenaAtmosphere(Max(0, FAtmCombo.ItemIndex));
  Idx := FCamList.ItemIndex;
  if (Idx >= 0) and (Idx < Length(FCena.Cameras)) then
  begin
    Eye := FCena.Cameras[Idx].EyeMM;
    Target := FCena.Cameras[Idx].TargetMM;
    FOV := FCena.Cameras[Idx].FOVDeg;
  end
  else
  begin
    Eye := EAV3(8500, -5500, 2600);
    Target := FViewport.Target;
    FOV := 55.0;
  end;
  SetLength(FRenderPixels, FRenderW * FRenderH);
  FCena.RenderImageToBuffer(FRenderW, FRenderH, Eye, Target, FOV, FCena.HourOfDay, True, FRenderPixels);
  FPages.ActivePageIndex := 1;
  FRenderBox.Invalidate;
  FStatusLabel.Caption := Format('Prévia renderizada (%dx%d, %.1fh).', [FRenderW, FRenderH, FCena.HourOfDay]);
end;

procedure TCenaMainForm.ExportPNGClick(Sender: TObject);
var D: TSaveDialog;
begin
  D := TSaveDialog.Create(Self);
  try
    D.Filter := 'PNG (*.png)|*.png'; D.DefaultExt := 'png'; D.FileName := 'render_cena.png';
    if not D.Execute then Exit;
    FCena.HourOfDay := StrToFloatDef(FHourEdit.Text, 14.5);
    FCena.RenderToPNG(D.FileName, 640, 400, Max(0, FCamList.ItemIndex), True);
    if (FTaskId <> '') and FileExists(D.FileName) then
      if FRenderedFiles.IndexOf(ExpandFileName(D.FileName)) < 0 then
        FRenderedFiles.Add(ExpandFileName(D.FileName));
    ShowMessage('Imagem exportada: ' + D.FileName);
  finally D.Free; end;
end;

procedure TCenaMainForm.ExportSequenceClick(Sender: TObject);
var D: TSelectDirectoryDialog; N: Integer;
  SequenceDir, FramePath: string;
  SequenceId: TGUID;
  SR: TSearchRec;
begin
  D := TSelectDirectoryDialog.Create(Self);
  try
    if not D.Execute then Exit;
    if CreateGUID(SequenceId) <> 0 then
      raise Exception.Create('Não foi possível identificar a sequência.');
    SequenceDir := IncludeTrailingPathDelimiter(D.FileName) + 'sequencia-' + GUIDToString(SequenceId);
    if not CreateDir(SequenceDir) then
      raise Exception.Create('Não foi possível criar a pasta da sequência.');
    N := FCena.RenderSequencePNG(SequenceDir, 320, 200, 8, 2.0);
    if (FTaskId <> '') and (N > 0) then
      if FindFirst(IncludeTrailingPathDelimiter(SequenceDir) + '*.png', faAnyFile, SR) = 0 then
      try
        repeat
          if (SR.Attr and faDirectory) = 0 then
          begin
            FramePath := ExpandFileName(IncludeTrailingPathDelimiter(SequenceDir) + SR.Name);
            if FRenderedFiles.IndexOf(FramePath) < 0 then FRenderedFiles.Add(FramePath);
          end;
        until FindNext(SR) <> 0;
      finally FindClose(SR); end;
    ShowMessage(Format('%d quadros PNG exportados em %s', [N, SequenceDir]));
  finally D.Free; end;
end;

procedure TCenaMainForm.DayPresetClick(Sender: TObject);
begin
  FCena.BeginUndoStep('Preset Dia');
  FHourEdit.Text := '13.5';
  RenderPreviewClick(nil);
end;

procedure TCenaMainForm.NightPresetClick(Sender: TObject);
begin
  FCena.BeginUndoStep('Preset Noite');
  FHourEdit.Text := '21.5';
  RenderPreviewClick(nil);
end;

procedure TCenaMainForm.AddCamFromViewClick(Sender: TObject);
var
  Yaw, Pitch: Double;
  Eye: TEAVec3;
begin
  FCena.BeginUndoStep('Adicionar câmera');
  Yaw := DegToRad(FViewport.YawDeg);
  Pitch := DegToRad(FViewport.PitchDeg);
  Eye := EAV3(
    FViewport.Target.X + FViewport.DistanceMM * Cos(Pitch) * Sin(Yaw),
    FViewport.Target.Y - FViewport.DistanceMM * Cos(Pitch) * Cos(Yaw),
    FViewport.Target.Z + FViewport.DistanceMM * Sin(Pitch));
  FCena.AddCamera(Format('cam-%d', [Length(FCena.Cameras) + 1]),
    Format('Câmera %d', [Length(FCena.Cameras) + 1]), Eye, FViewport.Target, 55.0);
  RefreshLists;
end;

procedure TCenaMainForm.UndoClick(Sender: TObject);
begin
  if FCena.Undo then
  begin
    FHourEdit.Text := FormatFloat('0.0', FCena.HourOfDay);
    FViewport.Mesh.Assign(FCena.SceneMesh);
    RefreshLists;
    RenderPreviewClick(nil);
    FStatusLabel.Caption := 'Cena restaurada (AIUndoHistory).';
  end;
end;

procedure TCenaMainForm.RedoClick(Sender: TObject);
begin
  if FCena.Redo then
  begin
    FHourEdit.Text := FormatFloat('0.0', FCena.HourOfDay);
    FViewport.Mesh.Assign(FCena.SceneMesh);
    RefreshLists;
    RenderPreviewClick(nil);
    FStatusLabel.Caption := 'Alteração refeita (AIUndoHistory).';
  end;
end;

procedure TCenaMainForm.ImportMaqueteClick(Sender: TObject);
var D: TOpenDialog;
begin
  D := TOpenDialog.Create(Self);
  try
    D.Filter := 'Pacote Maquete (*.maquete.pkg.json;*.json)|*.json';
    if not D.Execute then Exit;
    FCena.ImportMaquetePackage(D.FileName, True);
    FViewport.Mesh.Assign(FCena.SceneMesh);
    FViewport.FitToMesh;
    RefreshLists;
  except on E: Exception do MessageDlg('Criador de Cenas', E.Message, mtError, [mbOK], 0);
  end;
  D.Free;
end;

procedure TCenaMainForm.ImportLightsClick(Sender: TObject);
var D: TOpenDialog;
begin
  D := TOpenDialog.Create(Self);
  try
    D.Filter := 'Estado de Iluminação (*.json)|*.json';
    if not D.Execute then Exit;
    FCena.ImportLightingPackage(D.FileName);
    RefreshLists;
  except on E: Exception do MessageDlg('Iluminação', E.Message, mtError, [mbOK], 0);
  end;
  D.Free;
end;

procedure TCenaMainForm.SaveSceneClick(Sender: TObject);
var D: TSaveDialog;
begin
  D := TSaveDialog.Create(Self);
  try
    D.Filter := 'Cena (*.cena.json)|*.cena.json'; D.DefaultExt := 'cena.json'; D.FileName := 'projeto.cena.json';
    if not D.Execute then Exit;
    FCena.HourOfDay := StrToFloatDef(FHourEdit.Text, 14.5);
    FCena.SaveSceneFile(D.FileName);
    FCurrentFile := ExpandFileName(D.FileName);
    FStatusLabel.Caption := 'Cena salva: ' + ExtractFileName(D.FileName);
  finally D.Free; end;
end;

procedure TCenaMainForm.ReturnTaskClick(Sender: TObject);
var
  D: TSaveDialog;
  Pkg: TEAPackageManifest;
  P, Output: TJSONObject;
  Outputs: TJSONArray;
  Hash, RenderPath: string;
  I: Integer;
begin
  if FTaskId = '' then begin ShowMessage('Nenhuma tarefa ativa.'); Exit; end;
  if (FCurrentFile = '') or not FileExists(FCurrentFile) then
  begin ShowMessage('Salve a cena antes de gerar o retorno.'); Exit; end;
  D := TSaveDialog.Create(Self);
  try
    D.Filter := 'Retorno (*.return.json)|*.return.json';
    D.FileName := WFArg('--return-pkg');
    if D.FileName = '' then D.FileName := 'cena.return.json';
    D.Options := D.Options + [ofOverwritePrompt];
    if not D.Execute then Exit;
    if SameFileName(ExpandFileName(D.FileName), FCurrentFile) then
      raise Exception.Create('O retorno não pode substituir a cena.');
    if MessageDlg('Retorno', 'Salvar a cena atual e enviar para revisão?', mtConfirmation,
      [mbYes, mbNo], 0) <> mrYes then Exit;
    FCena.HourOfDay := StrToFloatDef(FHourEdit.Text, 14.5);
    FCena.SaveSceneFile(FCurrentFile);
    Hash := EASHA256File(FCurrentFile);
    if Hash = '' then raise Exception.Create('Falha ao verificar a cena.');
    Pkg := TEAPackageManifest.Create;
    try
      Pkg.PackageType := EA_PKG_RETORNO_TAREFA;
      Pkg.PackageId := 'return-' + FTaskId;
      Pkg.CreatedByApp := 'CriadorCenas';
      P := TJSONObject.Create;
      Pkg.Payload := P;
      P.Add('task_id', FTaskId);
      if FExecutionId <> '' then P.Add('execution_id', FExecutionId);
      P.Add('situacao', 'em_revisao');
      P.Add('mensagem', 'Cena disponível para revisão.');
      Outputs := TJSONArray.Create;
      P.Add('saidas', Outputs);
      Output := TJSONObject.Create;
      Outputs.Add(Output);
      Output.Add('arquivo', FCurrentFile);
      Output.Add('hash', Hash);
      for I := 0 to FRenderedFiles.Count - 1 do
      begin
        RenderPath := FRenderedFiles[I];
        if SameFileName(ExpandFileName(D.FileName), RenderPath) then
          raise Exception.Create('O retorno não pode substituir uma imagem.');
        if not FileExists(RenderPath) then
          raise Exception.Create('Imagem exportada não encontrada: ' + RenderPath);
        Hash := EASHA256File(RenderPath);
        if Hash = '' then raise Exception.Create('Falha ao verificar imagem: ' + RenderPath);
        Output := TJSONObject.Create;
        Outputs.Add(Output);
        Output.Add('arquivo', RenderPath);
        Output.Add('hash', Hash);
      end;
      Pkg.SaveToFile(D.FileName);
      FStatusLabel.Caption := 'Retorno gerado: ' + D.FileName;
    finally Pkg.Free; end;
  finally D.Free; end;
end;

procedure TCenaMainForm.OpenSceneClick(Sender: TObject);
var D: TOpenDialog;
begin
  D := TOpenDialog.Create(Self);
  try
    D.Filter := 'Cena (*.cena.json)|*.cena.json';
    if not D.Execute then Exit;
    FCena.LoadSceneFile(D.FileName);
    FViewport.Mesh.Assign(FCena.SceneMesh);
    FViewport.FitToMesh;
    RefreshLists;
  except on E: Exception do MessageDlg('Cena', E.Message, mtError, [mbOK], 0);
  end;
  D.Free;
end;

procedure TCenaMainForm.SetupClick(Sender: TObject);
begin
  EAShowSetup(Self);
end;

end.
