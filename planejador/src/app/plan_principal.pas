unit plan_principal;

{ Planejador - janela principal (etapa P1, com vinculos e diagrama de rede).
  Tabela de tarefas e Grafico de Gantt com o componente TAIGanttView da
  suite CHATGPT; caminho critico pelo TAICPMScheduler. A janela e montada
  em codigo, no mesmo estilo das demais aplicacoes da plataforma. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, DateUtils, StrUtils, Forms, Controls, Graphics, StdCtrls,
  ExtCtrls, Menus, Dialogs, Buttons, Spin, EditBtn, LCLType,
  aiprojectduration, aicpmscheduler, aitaskgraph, aiganttview, ainetworkview,
  fpjson, jsonparser, plan_tipos, plan_documento, plan_cronograma, plan_json,
  plan_sprints, plan_acompanhamento, plan_acompanhamento_ui, ea_money, plan_recursos, plan_recursos_ui, ea_config, ea_config_ui, plan_executor, plan_exemplos, plan_estilo, plan_pg_store, plan_pg_picker, ea_workflow, ea_workflow_ui, plan_p234, plan_p234_ui;

type
  TPLJanelaPrincipal = class(TForm)
  private
    FDoc: TPLProjeto;
    FWorkflow: TWorkflow;
    FWorkflowView: TWorkflowPanel;
    FLegacyHost: TPanel;
    FWorkflowToken: string;
    FWorkflowReady: Boolean;
    FResourcesPanel: TPLRecursosPanel;
    FTodoPanel: TPLSprintPanel;
    FCostsPanel: TPLCustosPanel;
    procedure TodoTaskSelected(Sender: TObject);
    procedure AoVistaTODO(Sender: TObject);
    procedure AoVistaCustos(Sender: TObject);
    procedure AoVistaRecursos(Sender: TObject);
    procedure ResourcesChanged(Sender: TObject);
    procedure ResourceTaskSelected(Sender: TObject);
    procedure RefreshResources;
    procedure TaskResourcesClick(Sender: TObject);
    procedure TaskCostsClick(Sender: TObject);
    procedure BuildWorkflow;
    procedure WorkflowShow(Sender: TObject);
    procedure PlanningShow(Sender: TObject);
    procedure WorkflowOpenCAD(Sender: TObject);
    procedure WorkflowIdentityChanged(Sender: TObject);
    procedure SendSelectedTask(Sender: TObject);
    procedure ApplyTaskReturn(Sender: TObject);
    procedure AoAcompanhamentoP3(Sender: TObject);
    procedure AoVincularObjetoP4(Sender: TObject);
    procedure AoDespacharPacoteP2(Sender: TObject);
    procedure AoReceberRetornoP2(Sender: TObject);
    procedure AoVisualizarResultadosP2(Sender: TObject);
    procedure AoVerificarRetornosP2(Sender: TObject);
    procedure AoAlternarMonitorRetornos(Sender: TObject);
    procedure AoMonitorRetornos(Sender: TObject);
    FMonitorRetornos: TTimer;
    procedure LoadResponsaveis;
    procedure ResolveExecutors;
    procedure ApplyExecutor(T: TPLTarefa; const Display: string);
    function PlanningAllowed: Boolean;
  private
    FCrono: TPLCronograma;
    FArquivo: string;
    FDBProjectId: string;
    FDBRevision: Int64;
    FAtualizando: Boolean;
    { componentes }
    FCabecalho: TPLCabecalho;
    FProjetoPainel: TPanel;
    FTarefaPainel: TScrollBox;
    FPassos: array[1..7] of TSpeedButton;
    FBotaoGantt, FBotaoRede: TSpeedButton;
    FEtapa: Integer;
    FGantt: TAIGanttView;
    FRede: TAINetworkView;
    FVistaRede: Boolean;
    FVincSucessora, FVincTipo: TComboBox;
    FVincLatencia: TEdit;
    FVincLista: TListBox;
    FStatus, FAviso: TLabel;
    FResumo: TLabel;
    FProjNome: TEdit;
    FProjObjetivo: TMemo;
    FProjInicio: TDateEdit;
    FTarId: TLabel;
    FTarNome, FTarDuracao, FTarPred: TEdit;
    FTarResp: TComboBox;
    FTarInicio: TDateEdit;
    FTarApp, FTarSituacao: TComboBox;
    FTarProgresso: TSpinEdit;
    FTarNotas: TMemo;
    FTarDatas: TLabel;
    FPainelTarefa: TWinControl;
    FAbrir: TOpenDialog;
    FSalvar: TSaveDialog;
    procedure MontarMenu;
    procedure SetupClick(Sender: TObject);
    procedure OpenLastProject(Sender: TObject);
    procedure RememberProject;
    procedure MontarNavegacao(P: TPanel);
    procedure MontarBarra(P: TPanel);
    procedure ExibirEtapa(ANumero: Integer);
    procedure AoNavegar(Sender: TObject);
    procedure AoValidar(Sender: TObject);
    procedure AoDetalhesTarefa(Sender: TObject);
    procedure MontarPainelProjeto(P: TPanel);
    procedure MontarPainelTarefa(P: TWinControl);
    procedure MontarGantt(P: TPanel);
    procedure MontarRede(P: TPanel);
    procedure PreencherRede;
    procedure MostrarVinculos;
    procedure Selecionar(I: Integer);
    procedure MostrarVista(ARede: Boolean);
    procedure MontarRodape;
    function Selecionada: TPLTarefa;
    procedure Recalcular(const AManterId: string = '');
    procedure RecalcularAssincrono(Data: PtrInt);
    procedure MostrarTarefa;
    procedure MostrarProjeto;
    procedure AtualizarTitulo;
    procedure Mensagem(const ATexto: string; AErro: Boolean = False);
    function ConfirmarDescartar: Boolean;
    procedure AbrirArquivo(const AArquivo: string);
    function SalvarEm(const AArquivo: string): Boolean;
    function SalvarBanco: Boolean;
    procedure AoAbrirBanco(Sender: TObject);
    procedure AoSalvarBanco(Sender: TObject);
    procedure AoExcluirBanco(Sender: TObject);
    { eventos }
    procedure AoNovo(Sender: TObject);
    procedure AoAbrir(Sender: TObject);
    procedure AoAbrirExemplo(Sender: TObject);
    procedure AoSalvar(Sender: TObject);
    procedure AoSalvarComo(Sender: TObject);
    procedure AoSair(Sender: TObject);
    procedure AoNovaTarefa(Sender: TObject);
    procedure AoNovoMarco(Sender: TObject);
    procedure AoExcluir(Sender: TObject);
    procedure AoSubir(Sender: TObject);
    procedure AoDescer(Sender: TObject);
    procedure AoAmpliar(Sender: TObject);
    procedure AoReduzir(Sender: TObject);
    procedure AoAjustar(Sender: TObject);
    procedure AoSobre(Sender: TObject);
    procedure AoSelecionarLinha(Sender: TObject; ARow: Integer);
    procedure AoEditarCelula(Sender: TObject; ARow, ACol: Integer; var AText: string;
      var Accept: Boolean);
    function AoDiaUtil(Sender: TObject; ADay: TDateTime): Boolean;
    procedure AoAlterarProjeto(Sender: TObject);
    procedure AoAplicarTarefa(Sender: TObject);
    procedure AoTecla(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AoFecharConsulta(Sender: TObject; var CanClose: Boolean);
    procedure AoMostrar(Sender: TObject);
    procedure AjustarAssincrono(Data: PtrInt);
    procedure AoVincular(Sender: TObject);
    procedure AoVincularProxima(Sender: TObject);
    procedure AoDesvincular(Sender: TObject);
    procedure AoRemoverVinculo(Sender: TObject);
    procedure AoVistaGantt(Sender: TObject);
    procedure AoVistaRede(Sender: TObject);
    procedure AoRedeSelecionar(Sender: TObject; ANode: Integer);
    procedure AoRedeLigar(Sender: TObject; AFromNode, AToNode: Integer; AAlt: Boolean);
    procedure AoRedeDuploClique(Sender: TObject; ANode: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  JanelaPrincipal: TPLJanelaPrincipal;

implementation

const
  COL_ID = 0; COL_NOME = 1; COL_DURACAO = 2; COL_INICIO = 3; COL_TERMINO = 4;
  COL_PRED = 5; COL_APP = 6; COL_FOLGA = 7; COL_EXECUTOR = 8; COL_CUSTO = 9;
  TITULO = 'Planejador';
  PL_ETAPAS: array[1..7] of string = (
    '1  Objetivo', '2  Tarefas', '3  Relações', '4  Recursos',
    '5  Cronograma', '6  TO-DO / Sprints', '7  Custos / relatórios');

function FmtData(D: TDateTime): string;
begin
  if D <= 0 then Result := '' else Result := FormatDateTime('dd"/"mm"/"yyyy', D);
end;

function FmtFolga(Minutos: Int64): string;
begin
  if Minutos = 0 then Exit('0');
  Result := FormatFloat('0.#', Minutos / PL_MINUTOS_POR_DIA) + 'd';
end;

{ ---------------- construcao ---------------- }

constructor TPLJanelaPrincipal.Create(AOwner: TComponent);
var Esq, Dir, Centro: TPanel;
begin
  inherited CreateNew(AOwner, 1);
  FWorkflow := TWorkflow.Create(WFArg('--workspace'));
  FWorkflowToken := WFArg('--session');
  FDoc := TPLProjeto.Create;
  FCrono := TPLCronograma.Create;
  Caption := TITULO;
  Width := 1360; Height := 880;
  Constraints.MinWidth := 1000; Constraints.MinHeight := 680;
  Position := poScreenCenter;
  Font.Name := PL_FONTE; Font.Size := 10;
  Color := clPLSuperficie;
  KeyPreview := True;
  OnKeyDown := @AoTecla;
  OnCloseQuery := @AoFecharConsulta;
  OnShow := @AoMostrar;
  ShowHint := True;

  FAbrir := TOpenDialog.Create(Self);
  FAbrir.Filter := 'Projeto do Planejador (*.plan.json)|*.plan.json|Todos os arquivos (*.*)|*.*';
  FAbrir.Title := 'Abrir arquivo local';
  FSalvar := TSaveDialog.Create(Self);
  FSalvar.Filter := FAbrir.Filter;
  FSalvar.DefaultExt := 'plan.json';
  FSalvar.Title := 'Salvar projeto';
  FSalvar.Options := FSalvar.Options + [ofOverwritePrompt];

  MontarMenu;
  FCabecalho := TPLCabecalho.Create(Self);
  FCabecalho.Parent := Self;
  FCabecalho.Configurar('Planejador', 'Engenharia e Arquitetura  •  tarefas, dependências e cronograma');
  MontarRodape;
  Esq := PLPainel(Self, Self, alLeft, 214, clPLCartao);
  Esq.BorderSpacing.Right := 1;
  MontarNavegacao(Esq);
  Dir := PLPainel(Self, Self, alRight, 336, clPLCartao);
  Dir.BorderSpacing.Left := 1;
  FProjetoPainel := PLPainel(Self, Dir, alClient, 0, clPLCartao);
  MontarPainelProjeto(FProjetoPainel);
  FTarefaPainel := TScrollBox.Create(Self);
  FTarefaPainel.Parent := Dir;
  FTarefaPainel.Align := alClient;
  FTarefaPainel.BorderStyle := bsNone;
  FTarefaPainel.Color := clPLCartao;
  FTarefaPainel.ParentColor := False;
  FTarefaPainel.HorzScrollBar.Visible := False;
  FTarefaPainel.VertScrollBar.Tracking := True;
  MontarPainelTarefa(FTarefaPainel);
  Centro := PLPainel(Self, Self, alClient, 0, clPLSuperficie);
  MontarBarra(Centro);
  MontarGantt(Centro);
  MontarRede(Centro);
  FResourcesPanel:=TPLRecursosPanel.Create(Self); FResourcesPanel.Parent:=Centro; FResourcesPanel.Align:=alClient; FResourcesPanel.Visible:=False;
  FResourcesPanel.OnChanged:=@ResourcesChanged; FResourcesPanel.OnSelectTask:=@ResourceTaskSelected;
  FTodoPanel:=TPLSprintPanel.Create(Self); FTodoPanel.Parent:=Centro; FTodoPanel.Align:=alClient; FTodoPanel.Visible:=False;
  FTodoPanel.OnChanged:=@ResourcesChanged; FTodoPanel.OnOpenTask:=@TodoTaskSelected;
  FCostsPanel:=TPLCustosPanel.Create(Self); FCostsPanel.Parent:=Centro; FCostsPanel.Align:=alClient; FCostsPanel.Visible:=False; FCostsPanel.OnChanged:=@ResourcesChanged;
  ExibirEtapa(1);

  if (ParamCount >= 1) and FileExists(ParamStr(1)) then
    AbrirArquivo(ParamStr(1))
  else
  begin
    FDoc.Novo('Novo projeto', Date);
    MostrarProjeto;
    Recalcular;
  end;
  BuildWorkflow;
end;

destructor TPLJanelaPrincipal.Destroy;
begin
  Application.RemoveAsyncCalls(Self);
  FWorkflow.Free;
  FCrono.Free;
  FDoc.Free;
  inherited Destroy;
end;

procedure TPLJanelaPrincipal.TodoTaskSelected(Sender: TObject);
begin ExibirEtapa(2); Selecionar(FTodoPanel.SelectedTask); end;
procedure TPLJanelaPrincipal.AoVistaTODO(Sender: TObject);
begin ExibirEtapa(6); end;
procedure TPLJanelaPrincipal.AoVistaCustos(Sender: TObject);
begin ExibirEtapa(7); end;
procedure TPLJanelaPrincipal.AoVistaRecursos(Sender: TObject);
begin ExibirEtapa(4); end;

procedure TPLJanelaPrincipal.ResourcesChanged(Sender: TObject);
begin if not PlanningAllowed then Exit; Recalcular; end;
procedure TPLJanelaPrincipal.ResourceTaskSelected(Sender: TObject);
begin ExibirEtapa(2); Selecionar(FResourcesPanel.SelectedTask); end;
procedure TPLJanelaPrincipal.RefreshResources;
var Users: TJSONArray;
begin
 if FResourcesPanel=nil then Exit; Users:=nil;
 try
  if FWorkflowReady and PlanningAllowed then Users:=FWorkflow.Users(FWorkflowToken);
  FResourcesPanel.Setup(FDoc,FCrono,Users);
  if FTodoPanel<>nil then FTodoPanel.Setup(FDoc,FCrono);
  if FCostsPanel<>nil then FCostsPanel.Setup(FDoc);
 finally Users.Free; end;
end;
procedure TPLJanelaPrincipal.TaskResourcesClick(Sender: TObject);
var T: TPLTarefa; Users: TJSONArray;
begin
 if not PlanningAllowed then Exit; T:=Selecionada; if T=nil then Exit;
 Users:=FWorkflow.Users(FWorkflowToken);
 try
  if PLEditTaskResources(Self,FDoc,T,Users,FArquivo) then Recalcular(T.ID);
 finally Users.Free; end;
end;
procedure TPLJanelaPrincipal.TaskCostsClick(Sender: TObject);
var T: TPLTarefa;
begin
 if not PlanningAllowed then Exit; T:=Selecionada; if T=nil then Exit;
 if PLEditTaskCosts(Self,FDoc,T) then Recalcular(T.ID);
end;

procedure TPLJanelaPrincipal.SetupClick(Sender: TObject);
begin EAShowSetup(Self); end;
procedure TPLJanelaPrincipal.RememberProject;
begin
  try EARememberProject('planner',FArquivo);
  except on E: Exception do Mensagem('Projeto disponível; falha ao atualizar Setup: '+E.Message,True); end;
end;
procedure TPLJanelaPrincipal.OpenLastProject(Sender: TObject);
var Path: string;
begin
  if not PlanningAllowed then begin ShowMessage('Este perfil acessa apenas a gestão de tarefas.'); Exit; end;
  try
    Path:=EALastProject('planner');
    if Path='' then begin ShowMessage('Nenhum projeto anterior do Planejador.'); Exit; end;
    if not FileExists(Path) then begin ShowMessage('O último projeto não foi encontrado: '+Path); Exit; end;
    if ConfirmarDescartar then AbrirArquivo(Path);
  except on E: Exception do ShowMessage(E.Message); end;
end;

procedure TPLJanelaPrincipal.MontarMenu;
var M: TMainMenu; Item: TMenuItem;

  function Add(Pai: TMenuItem; const ATexto: string; AClique: TNotifyEvent;
    AAtalho: TShortCut = 0): TMenuItem;
  begin
    Result := TMenuItem.Create(M);
    Result.Caption := ATexto;
    Result.OnClick := AClique;
    Result.ShortCut := AAtalho;
    Pai.Add(Result);
  end;

begin
  M := TMainMenu.Create(Self);
  Menu := M;
  Item := TMenuItem.Create(M); Item.Caption := '&Arquivo'; M.Items.Add(Item);
  Add(Item, '&Novo projeto', @AoNovo, ShortCut(VK_N, [ssCtrl]));
  Add(Item, '&Abrir arquivo...', @AoAbrir, ShortCut(VK_O, [ssCtrl]));
  Add(Item, 'Abrir exemplo &UBS', @AoAbrirExemplo);
  with Add(Item, 'Abrir exemplo de ala &hospitalar', @AoAbrirExemplo) do Tag:=1;
  with Add(Item, 'Abrir exemplo &residencial (uso geral)', @AoAbrirExemplo) do Tag:=2;
  Add(Item, '-', nil);
  Add(Item, '&Salvar', @AoSalvar, ShortCut(VK_S, [ssCtrl]));
  Add(Item, 'Salvar &como...', @AoSalvarComo, ShortCut(VK_S, [ssCtrl, ssShift]));
  Add(Item, '-', nil);
  Add(Item, 'Sai&r', @AoSair);
  Item := TMenuItem.Create(M); Item.Caption := '&Nuvem (opcional)'; M.Items.Add(Item);
  Add(Item, '&Abrir na nuvem...', @AoAbrirBanco);
  Add(Item, '&Salvar na nuvem...', @AoSalvarBanco);
  Add(Item, '&Excluir da nuvem...', @AoExcluirBanco);
  Item := TMenuItem.Create(M); Item.Caption := '&Tarefa'; M.Items.Add(Item);
  Add(Item, '&Nova tarefa', @AoNovaTarefa, ShortCut(VK_INSERT, []));
  Add(Item, 'Novo &marco', @AoNovoMarco, ShortCut(VK_INSERT, [ssShift]));
  Add(Item, '&Excluir tarefa', @AoExcluir, ShortCut(VK_DELETE, [ssCtrl]));
  Add(Item, '-', nil);
  Add(Item, '&Subir', @AoSubir, ShortCut(VK_UP, [ssAlt]));
  Add(Item, '&Descer', @AoDescer, ShortCut(VK_DOWN, [ssAlt]));
  Add(Item, '-', nil);
  Add(Item, '&Vincular à próxima', @AoVincularProxima, ShortCut(VK_F2, [ssCtrl]));
  Add(Item, 'Desvi&ncular tarefa', @AoDesvincular, ShortCut(VK_F2, [ssCtrl, ssShift]));
  Add(Item, '-', nil);
  Add(Item, 'Despachar pacote de tarefa (.task.json)...', @AoDespacharPacoteP2);
  Add(Item, 'Receber retorno de tarefa (.return.json)...', @AoReceberRetornoP2);
  Add(Item, 'Verificar retornos disponíveis...', @AoVerificarRetornosP2);
  Add(Item, 'Visualizar histórico de resultados...', @AoVisualizarResultadosP2);
  Add(Item, 'Ativar/desativar monitor de retornos', @AoAlternarMonitorRetornos);
  Add(Item, 'Vincular Objeto e Textura (P4)...', @AoVincularObjetoP4);
  Item := TMenuItem.Create(M); Item.Caption := '&Exibir'; M.Items.Add(Item);
  Add(Item, '&Ampliar escala', @AoAmpliar, ShortCut(VK_ADD, [ssCtrl]));
  Add(Item, '&Reduzir escala', @AoReduzir, ShortCut(VK_SUBTRACT, [ssCtrl]));
  Add(Item, 'A&justar ao projeto', @AoAjustar, ShortCut(VK_0, [ssCtrl]));
  Add(Item, '-', nil);
  Add(Item, '&Gráfico de Gantt', @AoVistaGantt, ShortCut(VK_1, [ssCtrl]));
  Add(Item, '&Diagrama de rede', @AoVistaRede, ShortCut(VK_2, [ssCtrl]));
  Add(Item, 'TO-DO e &sprints', @AoVistaTODO);
  Add(Item, 'Relatório semanal de &custos', @AoVistaCustos);
  Add(Item, 'Linha de Base, Curva S e &Calendário...', @AoAcompanhamentoP3);
  Add(Item, 'Detalhes da &tarefa', @AoDetalhesTarefa, ShortCut(VK_F2, [ssShift]));
  Add(Item, '&Recalcular cronograma', @AoValidar, ShortCut(VK_F9, []));
  Item := TMenuItem.Create(M); Item.Caption := '&Setup'; M.Items.Add(Item);
  Add(Item,'Configurações compartilhadas...',@SetupClick);
  with Add(Item,'Abrir último projeto do Planejador',@OpenLastProject) do
    try Hint:=EALastProject('planner'); except on E: Exception do ShowMessage('Falha ao ler Setup: '+E.Message); end;
  Item := TMenuItem.Create(M); Item.Caption := 'A&juda'; M.Items.Add(Item);
  Add(Item, '&Sobre o Planejador', @AoSobre);
end;

procedure TPLJanelaPrincipal.MontarNavegacao(P: TPanel);
var
  I: Integer;
  B: TSpeedButton;

  function Botao(const ATexto, ADica: string; X, Y, W: Integer;
    AClick: TNotifyEvent): TSpeedButton;
  begin
    Result := TSpeedButton.Create(Self);
    Result.Parent := P;
    Result.SetBounds(X, Y, W, 34);
    Result.Caption := ATexto;
    Result.Hint := ADica;
    Result.ShowHint := True;
    Result.Flat := True;
    Result.Font.Name := PL_FONTE;
    Result.Font.Size := 10;
    Result.OnClick := AClick;
  end;
begin
  for I := 1 to 7 do
  begin
    FPassos[I] := Botao(PL_ETAPAS[I], 'Etapa do projeto', 12,
      16 + (I - 1) * 44, 190, @AoNavegar);
    FPassos[I].Tag := I;
    FPassos[I].GroupIndex := 1;
    FPassos[I].AllowAllUp := False;
    if not (I in [1, 2, 3, 4, 5, 6, 7]) then
    begin
      FPassos[I].Enabled := False;
      FPassos[I].Hint := 'Etapa em desenvolvimento; ainda nao disponivel';
    end;
  end;
  B := Botao('Novo', 'Novo projeto (Ctrl+N)', 12, 332, 92, @AoNovo);
  B := Botao('Abrir', 'Abrir arquivo local (Ctrl+O)',
    110, 332, 92, @AoAbrir);
  B := Botao('Salvar', 'Salvar projeto no destino atual (Ctrl+S)',
    12, 372, 92, @AoSalvar);
  B := Botao('Exemplo', 'Abrir residencia de exemplo',
    110, 372, 92, @AoAbrirExemplo);
end;

procedure TPLJanelaPrincipal.ExibirEtapa(ANumero: Integer);
begin
  if not (ANumero in [1, 2, 3, 4, 5, 6, 7]) then Exit;
  FEtapa := ANumero;
  FPassos[ANumero].Down := True;
  FResourcesPanel.Visible:=ANumero=4; FTodoPanel.Visible:=ANumero=6; FCostsPanel.Visible:=ANumero=7;
  if not (ANumero in [4,6,7]) then begin FRede.Visible:=FVistaRede; FGantt.Visible:=not FVistaRede; end;
  FProjetoPainel.Visible := ANumero in [1,4,6,7];
  FTarefaPainel.Visible := not (ANumero in [1,4,6,7]);
  if ANumero = 1 then FProjetoPainel.BringToFront
  else FTarefaPainel.BringToFront;
  { A etapa Objetivo preserva a vista escolhida, como no MultiProject. }
  case ANumero of
    2, 5: MostrarVista(False);
    3: MostrarVista(True);
    4: begin FGantt.Visible:=False; FRede.Visible:=False; FResourcesPanel.BringToFront; end;
    6: begin FGantt.Visible:=False; FRede.Visible:=False; FTodoPanel.BringToFront; end;
    7: begin FGantt.Visible:=False; FRede.Visible:=False; FCostsPanel.BringToFront; end;
  end;
end;

procedure TPLJanelaPrincipal.AoNavegar(Sender: TObject);
begin
  if Sender is TSpeedButton then
    ExibirEtapa(TSpeedButton(Sender).Tag);
end;

procedure TPLJanelaPrincipal.AoDetalhesTarefa(Sender: TObject);
begin
  if Selecionada = nil then
  begin
    Mensagem('Selecione uma tarefa para abrir os detalhes.');
    Exit;
  end;
  ExibirEtapa(2);
  if FTarNome.CanFocus then FTarNome.SetFocus;
end;

procedure TPLJanelaPrincipal.AoValidar(Sender: TObject);
begin
  Recalcular;
  if FCrono.Valido then
    Mensagem(Format('Cronograma valido: %d tarefa(s), %d critica(s), %d aviso(s).',
      [FDoc.Count, FCrono.Criticas, FCrono.Avisos.Count]))
  else
    Mensagem('Cronograma invalido: ' + FCrono.Erro, True);
end;

procedure TPLJanelaPrincipal.MontarBarra(P: TPanel);
var
  B, Vistas, Acoes: TPanel;
  Btn: TSpeedButton;
begin
  B := PLPainel(Self, P, alTop, 88, clPLCartao);
  B.BorderSpacing.Bottom := 1;
  Vistas := PLPainel(Self, B, alTop, 44, clPLCartao);
  Acoes := PLPainel(Self, B, alClient, 0, clPLCartao);
  { alLeft exibe os botoes em ordem inversa a criacao. }
  { Vistas futuras ficam ocultas ate a implementacao, como no MultiProject. }
  Btn := PLBotao(Vistas, 'Linha do tempo', 'Vista planejada (ainda indisponivel)', nil);
  Btn.Enabled := False;
  Btn.Visible := False;
  Btn := PLBotao(Vistas, 'Calendário', 'Vista planejada (ainda indisponivel)', nil);
  Btn.Enabled := False;
  Btn.Visible := False;
  Btn := PLBotao(Vistas, 'Equipe', 'Recursos e alocações', @AoVistaRecursos);
  Btn := PLBotao(Vistas, 'TO-DO', 'Sprints e quadro de tarefas por usuário/recurso', @AoVistaTODO);
  FBotaoRede := PLBotao(Vistas, 'Rede', 'Diagrama de rede (Ctrl+2)', @AoVistaRede);
  FBotaoRede.GroupIndex := 2;
  FBotaoRede.AllowAllUp := False;
  FBotaoGantt := PLBotao(Vistas, 'Gantt', 'Grafico de Gantt (Ctrl+1)', @AoVistaGantt);
  FBotaoGantt.GroupIndex := 2;
  FBotaoGantt.AllowAllUp := False;
  FBotaoGantt.Down := True;
  { Barra curta para funcionar com 1024x768; gestao de tarefas no painel e menu. }
  PLBotao(Acoes, 'Ajustar', 'Ajustar a escala (Ctrl+0)', @AoAjustar);
  PLBotao(Acoes, 'Reduzir', 'Reduzir a escala de tempo', @AoReduzir);
  PLBotao(Acoes, 'Ampliar', 'Ampliar a escala de tempo', @AoAmpliar);
  PLSeparador(Acoes);
  PLBotao(Acoes, 'Nova tarefa', 'Inserir tarefa (Insert)', @AoNovaTarefa);
end;

procedure TPLJanelaPrincipal.MontarPainelProjeto(P: TPanel);
var Y: Integer;

  procedure Ajusta(C: TControl);
  begin
    C.Parent := P; C.Align := alTop; C.Top := Y; Inc(Y);
    C.BorderSpacing.Left := 12; C.BorderSpacing.Right := 12;
  end;

begin
  Y := 0;
  PLRotulo(P, 'PROJETO', True).Top := Y; Inc(Y);
  PLRotulo(P, 'Nome').Top := Y; Inc(Y);
  FProjNome := TEdit.Create(Self);
  Ajusta(FProjNome);
  FProjNome.OnChange := @AoAlterarProjeto;
  PLRotulo(P, 'Início').Top := Y; Inc(Y);
  FProjInicio := TDateEdit.Create(Self);
  Ajusta(FProjInicio);
  FProjInicio.DateOrder := doDMY;
  FProjInicio.OnChange := @AoAlterarProjeto;
  PLRotulo(P, 'Objetivo').Top := Y; Inc(Y);
  FProjObjetivo := TMemo.Create(Self);
  Ajusta(FProjObjetivo);
  FProjObjetivo.Height := 110;
  FProjObjetivo.ScrollBars := ssAutoVertical;
  FProjObjetivo.OnChange := @AoAlterarProjeto;
  PLRotulo(P, 'RESUMO', True).Top := Y; Inc(Y);
  FResumo := PLRotulo(P, '');
  FResumo.Top := Y; Inc(Y);
  FResumo.WordWrap := True;
  FResumo.Font.Color := clPLTexto;
  FResumo.AutoSize := True;
end;

procedure TPLJanelaPrincipal.MontarPainelTarefa(P: TWinControl);
var A: TPLAplicativo; S: TPLSituacao; Y: Integer; Bt: TButton;
  ActionRow: TPanel;

  function Campo(const ARotulo: string): TEdit;
  begin
    PLRotulo(P, ARotulo).Top := Y; Inc(Y);
    Result := TEdit.Create(Self);
    Result.Parent := P; Result.Align := alTop; Result.Top := Y; Inc(Y);
    Result.BorderSpacing.Left := 12; Result.BorderSpacing.Right := 12;
    Result.OnEditingDone := @AoAplicarTarefa;
  end;

  function Lista(const ARotulo: string): TComboBox;
  begin
    PLRotulo(P, ARotulo).Top := Y; Inc(Y);
    Result := TComboBox.Create(Self);
    Result.Parent := P; Result.Align := alTop; Result.Top := Y; Inc(Y);
    Result.Style := csDropDownList;
    Result.BorderSpacing.Left := 12; Result.BorderSpacing.Right := 12;
    Result.OnChange := @AoAplicarTarefa;
  end;

begin
  FPainelTarefa := P;
  Y := 0;
  { Mesmas acoes da etapa Tarefas do MultiProject, no painel lateral direito. }
  ActionRow := TPanel.Create(Self);
  ActionRow.Parent := P;
  ActionRow.Align := alTop;
  ActionRow.Height := 44;
  ActionRow.BevelOuter := bvNone;
  ActionRow.Color := clPLCartao;
  ActionRow.Tag := 26001;
  Bt := TButton.Create(Self);
  Bt.Parent := ActionRow;
  Bt.SetBounds(12, 5, 92, 32);
  Bt.Caption := 'Nova tarefa';
  Bt.Hint := 'Inserir tarefa (Insert)';
  Bt.ShowHint := True;
  Bt.OnClick := @AoNovaTarefa;
  Bt := TButton.Create(Self);
  Bt.Parent := ActionRow;
  Bt.SetBounds(112, 5, 84, 32);
  Bt.Caption := 'Marco';
  Bt.Hint := 'Inserir marco (Shift+Insert)';
  Bt.ShowHint := True;
  Bt.OnClick := @AoNovoMarco;
  Bt := TButton.Create(Self);
  Bt.Parent := ActionRow;
  Bt.SetBounds(204, 5, 94, 32);
  Bt.Caption := 'Excluir';
  Bt.Hint := 'Excluir a tarefa selecionada';
  Bt.ShowHint := True;
  Bt.OnClick := @AoExcluir;
  Inc(Y);
  PLRotulo(P, 'TAREFA', True).Top := Y; Inc(Y);
  FTarId := PLRotulo(P, '—'); FTarId.Top := Y; Inc(Y);
  FTarId.Font.Color := clPLPrimaria; FTarId.Font.Style := [fsBold];
  FTarNome := Campo('Nome');
  FTarDuracao := Campo('Duração (ex.: 5d, 2sem, 4h; 0d = marco)');
  FTarPred := Campo('Predecessoras (ex.: T-0001; T-0002II+1d)');
  FTarApp := Lista('Aplicativo responsável');
  for A := Low(A) to High(A) do FTarApp.Items.Add(PL_APLICATIVO_NOME[A]);
  PLRotulo(P,'Início solicitado (vazio = automático)').Top:=Y; Inc(Y);
  FTarInicio:=TDateEdit.Create(Self); FTarInicio.Parent:=P; FTarInicio.Align:=alTop;
  FTarInicio.Top:=Y; Inc(Y); FTarInicio.DateOrder:=doDMY;
  FTarInicio.BorderSpacing.Left:=12; FTarInicio.BorderSpacing.Right:=12;
  FTarInicio.OnEditingDone:=@AoAplicarTarefa;
  FTarResp := Lista('Executor (usuário; vazio = administrador)');
  FTarResp.Style:=csDropDownList;
  FTarSituacao := Lista('Situação');
  for S := Low(S) to High(S) do FTarSituacao.Items.Add(PL_SITUACAO_NOME[S]);
  PLRotulo(P, 'Progresso (%)').Top := Y; Inc(Y);
  FTarProgresso := TSpinEdit.Create(Self);
  FTarProgresso.Parent := P; FTarProgresso.Align := alTop; FTarProgresso.Top := Y; Inc(Y);
  FTarProgresso.MinValue := 0; FTarProgresso.MaxValue := 100; FTarProgresso.Increment := 10;
  FTarProgresso.BorderSpacing.Left := 12; FTarProgresso.BorderSpacing.Right := 12;
  FTarProgresso.OnEditingDone := @AoAplicarTarefa;
  PLRotulo(P, 'Notas').Top := Y; Inc(Y);
  FTarNotas := TMemo.Create(Self);
  FTarNotas.Parent := P; FTarNotas.Align := alTop; FTarNotas.Top := Y; Inc(Y);
  FTarNotas.Height := 80; FTarNotas.ScrollBars := ssAutoVertical;
  FTarNotas.BorderSpacing.Left := 12; FTarNotas.BorderSpacing.Right := 12;
  FTarNotas.OnEditingDone := @AoAplicarTarefa;
  Bt:=TButton.Create(Self); Bt.Parent:=P; Bt.Align:=alTop; Bt.Top:=Y; Inc(Y); Bt.Height:=34;
  Bt.Caption:='Recursos / arquivos de entrada e saída'; Bt.OnClick:=@TaskResourcesClick;
  Bt:=TButton.Create(Self); Bt.Parent:=P; Bt.Align:=alTop; Bt.Top:=Y; Inc(Y); Bt.Height:=34;
  Bt.Caption:='Compor custos da tarefa'; Bt.OnClick:=@TaskCostsClick;
  FTarDatas := PLRotulo(P, ''); FTarDatas.Top := Y; Inc(Y);
  FTarDatas.WordWrap := True; FTarDatas.AutoSize := True;
  Bt := TButton.Create(Self);
  Bt.Parent := P; Bt.Align := alTop; Bt.Top := Y; Inc(Y);
  Bt.Caption := 'Aplicar alterações';
  Bt.BorderSpacing.Left := 12; Bt.BorderSpacing.Right := 12; Bt.BorderSpacing.Top := 10;
  Bt.OnClick := @AoAplicarTarefa;

  { vinculos, como na pagina Relacoes do MultiProject }
  PLRotulo(P, 'VÍNCULOS', True).Top := Y; Inc(Y);
  FVincSucessora := Lista('Sucessora (tarefa que depende desta)');
  FVincSucessora.OnChange := nil;
  FVincTipo := Lista('Tipo');
  FVincTipo.OnChange := nil;
  FVincTipo.Items.Add('TI - término-início');
  FVincTipo.Items.Add('II - início-início');
  FVincTipo.Items.Add('TT - término-término');
  FVincTipo.Items.Add('IT - início-término');
  FVincTipo.ItemIndex := 0;
  FVincLatencia := Campo('Latência (ex.: +2d, -4h, +10%)');
  FVincLatencia.OnEditingDone := nil;
  Bt := TButton.Create(Self);
  Bt.Parent := P; Bt.Align := alTop; Bt.Top := Y; Inc(Y);
  Bt.Caption := 'Vincular';
  Bt.BorderSpacing.Left := 12; Bt.BorderSpacing.Right := 12; Bt.BorderSpacing.Top := 8;
  Bt.OnClick := @AoVincular;
  Bt := TButton.Create(Self);
  Bt.Parent := P; Bt.Align := alTop; Bt.Top := Y; Inc(Y);
  Bt.Caption := 'Vincular à próxima (Ctrl+F2)';
  Bt.BorderSpacing.Left := 12; Bt.BorderSpacing.Right := 12; Bt.BorderSpacing.Top := 4;
  Bt.OnClick := @AoVincularProxima;
  PLRotulo(P, 'Vínculos da tarefa').Top := Y; Inc(Y);
  FVincLista := TListBox.Create(Self);
  FVincLista.Parent := P; FVincLista.Align := alTop; FVincLista.Top := Y; Inc(Y);
  FVincLista.Height := 110;
  FVincLista.BorderSpacing.Left := 12; FVincLista.BorderSpacing.Right := 12;
  Bt := TButton.Create(Self);
  Bt.Parent := P; Bt.Align := alTop; Bt.Top := Y; Inc(Y);
  Bt.Caption := 'Remover vínculo';
  Bt.BorderSpacing.Left := 12; Bt.BorderSpacing.Right := 12; Bt.BorderSpacing.Top := 4;
  Bt.BorderSpacing.Bottom := 12;
  Bt.OnClick := @AoRemoverVinculo;
end;

procedure TPLJanelaPrincipal.MontarGantt(P: TPanel);
begin
  FGantt := TAIGanttView.Create(Self);
  FGantt.Parent := P;
  FGantt.Align := alClient;
  FGantt.BorderSpacing.Around := 8;
  FGantt.Font.Name := PL_FONTE;
  FGantt.Font.Size := 9;
  FGantt.TableWidth := 600;
  FGantt.RowHeight := 26;
  FGantt.ColorBackground := clPLCartao;
  FGantt.ColorText := clPLTexto;
  FGantt.ColorMuted := clPLSuave;
  FGantt.ColorGrid := clPLBorda;
  FGantt.ColorHeader := clPLSuperficie;
  FGantt.ColorHeaderText := clPLTexto;
  FGantt.ColorBar := clPLPrimaria;
  FGantt.ColorCritical := clPLPerigo;
  FGantt.ColorMilestone := clPLMarinho;
  FGantt.ColorProgress := RGBToColor(30, 58, 138);
  FGantt.ColorSelection := RGBToColor(219, 234, 254);
  FGantt.ColorNonWork := RGBToColor(248, 250, 252);
  FGantt.ColorLink := clPLSuave;
  FGantt.ColorStatusLine := clPLSucesso;
  FGantt.StatusDate := Date;
  FGantt.AddColumn('ID', 66);
  FGantt.AddColumn('Nome da tarefa', 190, True);
  FGantt.AddColumn('Duração', 62, True, taRightJustify);
  FGantt.AddColumn('Início', 78);
  FGantt.AddColumn('Término', 78);
  FGantt.AddColumn('Predecessoras', 100, True);
  FGantt.AddColumn('Aplicativo', 110);
  FGantt.AddColumn('Folga', 48, False, taRightJustify);
  FGantt.AddColumn('Executor',150);
  FGantt.AddColumn('Custo computado',130,False,taRightJustify);
  FGantt.OnSelectRow := @AoSelecionarLinha;
  FGantt.OnCellEdited := @AoEditarCelula;
  FGantt.OnIsWorkingDay := @AoDiaUtil;
end;

procedure TPLJanelaPrincipal.MontarRede(P: TPanel);
begin
  FRede := TAINetworkView.Create(Self);
  FRede.Parent := P;
  FRede.Align := alClient;
  FRede.BorderSpacing.Around := 8;
  FRede.Font.Name := PL_FONTE;
  FRede.Font.Size := 9;
  FRede.BoxWidth := 250;
  FRede.BoxHeight := 86;
  FRede.ColorBackground := clPLSuperficie;
  FRede.ColorBox := clPLCartao;
  FRede.ColorBorder := clPLBorda;
  FRede.ColorText := clPLTexto;
  FRede.ColorMuted := clPLSuave;
  FRede.ColorCritical := clPLPerigo;
  FRede.ColorSelection := clPLPrimaria;
  FRede.ColorPredecessor := RGBToColor(14, 165, 233);
  FRede.ColorSuccessor := clPLSucesso;
  FRede.ColorLink := RGBToColor(148, 163, 184);
  FRede.ColorGroup := clPLSuave;
  FRede.OnSelect := @AoRedeSelecionar;
  FRede.OnCreateLink := @AoRedeLigar;
  FRede.OnNodeDblClick := @AoRedeDuploClique;
  FRede.Visible := False;
end;

procedure TPLJanelaPrincipal.MontarRodape;
var R: TPanel; Validar: TButton;
begin
  R := PLPainel(Self, Self, alBottom, 66, clPLCartao);
  Validar := TButton.Create(Self);
  Validar.Parent := R;
  Validar.Align := alRight;
  Validar.Width := 115;
  Validar.Caption := 'Validar';
  Validar.Hint := 'Conferir o cronograma e o caminho critico';
  Validar.ShowHint := True;
  Validar.OnClick := @AoValidar;
  Validar.BorderSpacing.Right := 16;
  Validar.BorderSpacing.Top := 14;
  Validar.BorderSpacing.Bottom := 14;
  FStatus := TLabel.Create(Self);
  FStatus.Parent := R; FStatus.Align := alTop;
  FStatus.BorderSpacing.Left := 14; FStatus.BorderSpacing.Top := 9;
  FStatus.Font.Color := clPLTexto;
  FAviso := TLabel.Create(Self);
  FAviso.Parent := R; FAviso.Align := alClient;
  FAviso.BorderSpacing.Left := 14; FAviso.BorderSpacing.Top := 4;
  FAviso.Font.Color := clPLSuave;
end;

{ ---------------- estado e exibicao ---------------- }

function TPLJanelaPrincipal.Selecionada: TPLTarefa;
var R: Integer;
begin
  R := FGantt.Selected;
  if (R >= 0) and (R < FDoc.Count) then Result := FDoc[R] else Result := nil;
end;

procedure TPLJanelaPrincipal.Mensagem(const ATexto: string; AErro: Boolean);
begin
  FAviso.Caption := ATexto;
  if AErro then FAviso.Font.Color := clPLPerigo else FAviso.Font.Color := clPLSuave;
end;

procedure TPLJanelaPrincipal.AtualizarTitulo;
var N: string;
begin
  if FDBProjectId <> '' then N := FDoc.Nome + ' [nuvem]'
  else if FArquivo = '' then N := 'sem título [local]'
  else N := ExtractFileName(FArquivo) + ' [local]';
  if FDoc.Modificado then N := N + ' *';
  Caption := Format('%s — %s', [TITULO, N]);
end;

procedure TPLJanelaPrincipal.Recalcular(const AManterId: string);
var
  I, J, K, Sel: Integer;
  T: TPLTarefa;
  Row: TAIGanttRow;
  Res: TAICPMResult;
  Lk: TAITaskLink;
  Id: string;
begin
  Id := AManterId;
  if (Id = '') and (Selecionada <> nil) then Id := Selecionada.Id;
  ResolveExecutors;
  FCrono.Calcular(FDoc);
  if FCrono.Valido then PLAtualizarSprints(FDoc,FCrono);
  if FWorkflowReady and PlanningAllowed then FDoc.RegistrarCustos(Date);
  FGantt.BeginUpdate;
  try
    FGantt.Clear;
    for I := 0 to FDoc.Count - 1 do
    begin
      T := FDoc[I];
      if FCrono.Valido then Res := FCrono.Resultado[I]
      else FillChar(Res, SizeOf(Res), 0);
      if T.Marco then
        Row := AIGanttRow(T.Id, 0, Res.Start, Res.Start, agbMilestone)
      else
        Row := AIGanttRow(T.Id, 0, Res.Start, Res.Finish, agbTask);
      SetLength(Row.Cells, 10);
      Row.Cells[COL_ID] := T.Id;
      Row.Cells[COL_CUSTO]:=EAMoneyText(FDoc.CustoTarefa(T));
      Row.Cells[COL_NOME] := T.Nome;
      if FCrono.Conflito[I] then Row.Cells[COL_NOME]:='⚠ CONFLITO — '+T.Nome;
      Row.Cells[COL_EXECUTOR]:=T.ExecutorNome;
      if Row.Cells[COL_EXECUTOR]='' then Row.Cells[COL_EXECUTOR]:=T.Responsavel;
      Row.Cells[COL_DURACAO] := FDoc.TextoDuracao(T);
      Row.Cells[COL_INICIO] := FmtData(Res.Start);
      Row.Cells[COL_TERMINO] := FmtData(Res.Finish);
      Row.Cells[COL_PRED] := FDoc.TextoPredecessoras(T);
      if T.Aplicativo = plaNenhum then Row.Cells[COL_APP] := ''
      else Row.Cells[COL_APP] := PL_APLICATIVO_NOME[T.Aplicativo];
      if FCrono.Valido then Row.Cells[COL_FOLGA] := FmtFolga(Res.TotalSlack);
      Row.Critical := FCrono.Valido and (Res.Critical or FCrono.Conflito[I]);
      Row.Progress := T.Progresso;
      Row.Tag := I;
      FGantt.AddRow(Row);
    end;
    if FCrono.Valido then
      for K := 0 to FCrono.Grafo.LinkCount - 1 do
      begin
        Lk := FCrono.Grafo.Links[K];
        I := Lk.FromNode; J := Lk.ToNode;
        FGantt.AddLink(I, J, Ord(Lk.LinkType),
          FCrono.Resultado[I].Critical and FCrono.Resultado[J].Critical);
      end;
  finally
    FGantt.EndUpdate;
  end;
  PreencherRede;
  RefreshResources;
  if FGantt.Origin <= 0 then
  begin
    FGantt.FitToRows;
    if Visible then Application.QueueAsyncCall(@AjustarAssincrono, 0);
  end;
  Sel := FDoc.IndiceDe(Id);
  if (Sel < 0) and (FDoc.Count > 0) then Sel := 0;
  if Sel >= 0 then FGantt.Selected := Sel;
  { rodape e resumo }
  if not FCrono.Valido then
  begin
    FStatus.Caption := 'Cronograma não calculado';
    Mensagem(FCrono.Erro, True);
    FResumo.Caption := '';
  end
  else
  begin
    FStatus.Caption := Format('%d tarefas  •  término %s  •  %d no caminho crítico',
      [FDoc.Count, FmtData(FCrono.Termino), FCrono.Criticas]);
    if FCrono.Avisos.Count > 0 then Mensagem(FCrono.Avisos[0], True)
    else if FAviso.Font.Color <> clPLPerigo then Mensagem('');
    FResumo.Caption := Format('Tarefas: %d'#10'Início: %s'#10'Término: %s'#10 +
      'Duração: %d dias úteis'#10'Caminho crítico: %d tarefas',
      [FDoc.Count, FmtData(FCrono.Inicio), FmtData(FCrono.Termino),
       Round(FDoc.Calendario.WorkingMinutesBetween(FCrono.Inicio, FCrono.Termino) / PL_MINUTOS_POR_DIA),
       FCrono.Criticas]);
  end;
  FResumo.Caption:=FResumo.Caption+#10+'Custo previsto: '+EAMoneyText(FDoc.CustoPrevistoProjeto)+#10+'Custo computado: '+EAMoneyText(FDoc.CustoComputadoProjeto);
  MostrarTarefa;
  AtualizarTitulo;
end;

procedure TPLJanelaPrincipal.RecalcularAssincrono(Data: PtrInt);
begin
  Recalcular;
end;

procedure TPLJanelaPrincipal.MostrarProjeto;
begin
  FAtualizando := True;
  try
    FProjNome.Text := FDoc.Nome;
    FProjObjetivo.Text := FDoc.Objetivo;
    FProjInicio.Date := FDoc.Inicio;
  finally
    FAtualizando := False;
  end;
end;

procedure TPLJanelaPrincipal.MostrarTarefa;
var T: TPLTarefa; R: TAICPMResult; I: Integer; C: TControl;
begin
  T := Selecionada;
  FAtualizando := True;
  try
    for I := 0 to FPainelTarefa.ControlCount - 1 do
    begin
      C := FPainelTarefa.Controls[I];
      if (not (C is TLabel)) and (C.Tag <> 26001) then C.Enabled := T <> nil;
    end;
    if T = nil then
    begin
      FTarId.Caption := 'Nenhuma tarefa selecionada';
      FTarNome.Text := ''; FTarDuracao.Text := ''; FTarPred.Text := '';
      FTarInicio.Clear; FTarResp.ItemIndex := -1; FTarNotas.Text := ''; FTarApp.ItemIndex := -1;
      FTarSituacao.ItemIndex := -1; FTarProgresso.Value := 0; FTarDatas.Caption := '';
      FVincLista.Items.Clear;
      FVincSucessora.Items.Clear;
      Exit;
    end;
    if T.Marco then FTarId.Caption := T.Id + '  •  marco' else FTarId.Caption := T.Id;
    FTarNome.Text := T.Nome;
    FTarDuracao.Text := FDoc.TextoDuracao(T);
    FTarPred.Text := FDoc.TextoPredecessoras(T);
    FTarApp.ItemIndex := Ord(T.Aplicativo);
    if T.InicioSolicitado>0 then FTarInicio.Date:=T.InicioSolicitado else FTarInicio.Clear;
    FTarResp.ItemIndex:=FTarResp.Items.IndexOf(T.ExecutorNome+' ('+T.Responsavel+')');
    FTarSituacao.ItemIndex := Ord(T.Situacao);
    FTarProgresso.Value := T.Progresso;
    FTarNotas.Text := T.Notas;
    if FCrono.Valido then
    begin
      R := FCrono.Resultado[FDoc.IndiceDe(T.Id)];
      FTarDatas.Caption := Format('Início: %s'#10'Término: %s'#10'Folga total: %s%s',
        [FormatDateTime('dd"/"mm"/"yyyy hh":"nn', R.Start), FormatDateTime('dd"/"mm"/"yyyy hh":"nn', R.Finish),
         FmtFolga(R.TotalSlack), IfThen(R.Critical, #10'No caminho crítico', '')]);
    end
    else
      FTarDatas.Caption := '';
    FTarDatas.Caption:=FTarDatas.Caption+#10+'Custo previsto: '+EAMoneyText(FDoc.CustoTarefa(T,False))+#10+'Custo de saída: '+EAMoneyText(FDoc.CustoTarefa(T))+#10+'Recursos vinculados: '+IntToStr(Length(T.Alocacoes));
    FTarDatas.Font.Color:=clPLTexto;
    if FCrono.Conflito[FDoc.IndiceDe(T.Id)] then begin
      FTarDatas.Caption:=FTarDatas.Caption+#10+'CONFLITO: recurso sobrecarregado ou indisponível';
      FTarDatas.Font.Color:=clPLPerigo;
    end;
  finally
    FAtualizando := False;
  end;
  MostrarVinculos;
end;

{ ---------------- arquivos ---------------- }

function TPLJanelaPrincipal.ConfirmarDescartar: Boolean;
begin
  Result := True;
  if not FDoc.Modificado then Exit;
  case MessageDlg('Planejador', 'O projeto tem alterações não salvas. Deseja salvá-las?',
    mtConfirmation, [mbYes, mbNo, mbCancel], 0) of
    mrYes: if FDBProjectId <> '' then Result := SalvarBanco
      else Result := SalvarEm(FArquivo);
    mrNo: Result := True;
  else
    Result := False;
  end;
end;

procedure TPLJanelaPrincipal.AbrirArquivo(const AArquivo: string);
begin
  try
    { PLCarregarProjeto valida em documento temporario e somente entao
      troca o projeto ativo; uma falha nao altera nome, caminho ou tarefas. }
    PLCarregarProjeto(FDoc, AArquivo);
    FArquivo := AArquivo;
    FDBProjectId := '';
    FDBRevision := 0;
    Mensagem('Projeto aberto: ' + ExtractFileName(AArquivo));
  except
    on E: Exception do
    begin
      Mensagem('Não foi possível abrir o arquivo: ' + E.Message, True);
      Exit;
    end;
  end;
  RememberProject;
  MostrarProjeto;
  FGantt.Origin := 0;
  Recalcular;
end;

function TPLJanelaPrincipal.SalvarEm(const AArquivo: string): Boolean;
var A: string;
begin
  Result := False;
  A := AArquivo;
  if A = '' then
  begin
    FSalvar.FileName := FDoc.Nome + PL_EXTENSAO;
    if not FSalvar.Execute then Exit;
    A := FSalvar.FileName;
    if not AnsiEndsText(PL_EXTENSAO, A) then A := ChangeFileExt(A, '') + PL_EXTENSAO;
  end;
  try
    FDoc.RegistrarCustos(Date);
    PLSalvarProjeto(FDoc, A);
    FArquivo := A;
    FDBProjectId := '';
    FDBRevision := 0;
    Mensagem('Projeto salvo: ' + ExtractFileName(A));
    Result := True;
  except
    on E: Exception do Mensagem('Erro ao salvar: ' + E.Message, True);
  end;
  if Result then RememberProject;
  AtualizarTitulo;
end;


{ ---------------- banco PostgreSQL opcional ---------------- }

function TPLJanelaPrincipal.SalvarBanco: Boolean;
var
  O: TJSONObject;
  DocumentText, NewId: string;
  NewRevision: Int64;
begin
  Result := False;
  if not PLPGEnabled then
  begin
    Mensagem('PostgreSQL desabilitado. Use Arquivo > Salvar ou configure o banco.', True);
    Exit;
  end;
  O := nil;
  try
    O := PLProjetoParaJSON(FDoc);
    DocumentText := O.AsJSON;
    if FDBProjectId = '' then
    begin
      PLPGCreate(FDoc.Nome, DocumentText, NewId, NewRevision);
      FDBProjectId := NewId;
    end
    else
      PLPGUpdate(FDBProjectId, FDoc.Nome, DocumentText, FDBRevision, NewRevision);
    FDBRevision := NewRevision;
    FArquivo := '';
    FDoc.Modificado := False;
    AtualizarTitulo;
    Mensagem('Projeto salvo no PostgreSQL (revisão ' + IntToStr(NewRevision) + ').');
    Result := True;
  except
    on E: Exception do
      Mensagem('PostgreSQL: ' + E.Message, True);
  end;
  O.Free;
end;

procedure TPLJanelaPrincipal.AoSalvarBanco(Sender: TObject);
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  SalvarBanco;
end;

procedure TPLJanelaPrincipal.AoAbrirBanco(Sender: TObject);
var
  Projects: TPLStoredProjects;
  Index: Integer;
  ProjectName, DocumentText: string;
  NewRevision: Int64;
  Data: TJSONData;
  Temp: TPLProjeto;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  if not PLPGEnabled then
  begin
    Mensagem('PostgreSQL desabilitado; os arquivos locais continuam disponíveis.', True);
    Exit;
  end;
  try
    PLPGList(Projects);
    if not PLPGChooseProject(Self, Projects, Index) then Exit;
    if not ConfirmarDescartar then Exit;
    PLPGRead(Projects[Index].Id, ProjectName, DocumentText, NewRevision);
    Data := GetJSON(DocumentText);
    try
      if not (Data is TJSONObject) then
        raise Exception.Create('Documento armazenado não é um objeto JSON.');
      Temp := TPLProjeto.Create;
      try
        PLProjetoDeJSON(Temp, TJSONObject(Data));
        FDoc.TrocarCom(Temp);
      finally
        Temp.Free;
      end;
    finally
      Data.Free;
    end;
    FDoc.Modificado := False;
    FArquivo := '';
    FDBProjectId := Projects[Index].Id;
    FDBRevision := NewRevision;
    MostrarProjeto;
    FGantt.Origin := 0;
    Recalcular;
    Mensagem('Projeto aberto do PostgreSQL: ' + ProjectName);
  except
    on E: Exception do Mensagem('Falha ao abrir do PostgreSQL: ' + E.Message, True);
  end;
end;

procedure TPLJanelaPrincipal.AoExcluirBanco(Sender: TObject);
var
  Projects: TPLStoredProjects;
  Index: Integer;
  Revision: Int64;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  if not PLPGEnabled then
  begin
    Mensagem('PostgreSQL desabilitado.', True);
    Exit;
  end;
  try
    PLPGList(Projects);
    if not PLPGChooseProject(Self, Projects, Index) then Exit;
    if MessageDlg('Excluir projeto no PostgreSQL',
      'Excluir permanentemente o projeto "' + Projects[Index].Name +
      '" do banco? Os arquivos locais não serão apagados.',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
    Revision := Projects[Index].Revision;
    if Projects[Index].Id = FDBProjectId then Revision := FDBRevision;
    PLPGDelete(Projects[Index].Id, Revision);
    if Projects[Index].Id = FDBProjectId then
    begin
      FDBProjectId := '';
      FDBRevision := 0;
      FDoc.Modificado := True;
      AtualizarTitulo;
    end;
    Mensagem('Projeto excluído apenas do PostgreSQL. Arquivos locais preservados.');
  except
    on E: Exception do Mensagem('Falha ao excluir do PostgreSQL: ' + E.Message, True);
  end;
end;

{ ---------------- eventos ---------------- }

procedure TPLJanelaPrincipal.AoNovo(Sender: TObject);
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  if not ConfirmarDescartar then Exit;
  FDoc.Novo('Novo projeto', Date);
  FArquivo := '';
  FDBProjectId := '';
  FDBRevision := 0;
  MostrarProjeto;
  FGantt.Origin := 0;
  Recalcular;
  Mensagem('Novo projeto criado. Use Insert para incluir tarefas.');
end;

procedure TPLJanelaPrincipal.AoAbrir(Sender: TObject);
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  if not ConfirmarDescartar then Exit;
  if FAbrir.Execute then AbrirArquivo(FAbrir.FileName);
end;

procedure TPLJanelaPrincipal.AoAbrirExemplo(Sender: TObject);
var ExampleKind: Integer;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  if not ConfirmarDescartar then Exit;
  ExampleKind:=0; if Sender is TMenuItem then ExampleKind:=TMenuItem(Sender).Tag;
  case ExampleKind of
    1: PLCarregarExemploSaude(FDoc,IncDay(Date,1),True);
    2: PLCarregarExemploResidencia(FDoc,IncDay(Date,1));
  else PLCarregarExemploSaude(FDoc,IncDay(Date,1),False); end;
  FArquivo := '';
  FDBProjectId := '';
  FDBRevision := 0;
  MostrarProjeto;
  FGantt.Origin := 0;
  Recalcular;
  Mensagem('Exemplo carregado: '+FDoc.Nome);
end;

procedure TPLJanelaPrincipal.AoSalvar(Sender: TObject);
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  if FDBProjectId <> '' then SalvarBanco
  else SalvarEm(FArquivo);
end;

procedure TPLJanelaPrincipal.AoSalvarComo(Sender: TObject);
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  SalvarEm('');
end;

procedure TPLJanelaPrincipal.AoSair(Sender: TObject);
begin
  Close;
end;

procedure TPLJanelaPrincipal.AoNovaTarefa(Sender: TObject);
var T: TPLTarefa; Pos: Integer;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  Pos := FGantt.Selected + 1;
  if Pos <= 0 then Pos := FDoc.Count;
  T := FDoc.NovaTarefa('Nova tarefa', False, Pos);
  Recalcular(T.Id);
  FGantt.EditCell(FDoc.IndiceDe(T.Id), COL_NOME);
end;

procedure TPLJanelaPrincipal.AoNovoMarco(Sender: TObject);
var T: TPLTarefa; Pos: Integer;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  Pos := FGantt.Selected + 1;
  if Pos <= 0 then Pos := FDoc.Count;
  T := FDoc.NovaTarefa('Novo marco', True, Pos);
  Recalcular(T.Id);
  FGantt.EditCell(FDoc.IndiceDe(T.Id), COL_NOME);
end;

procedure TPLJanelaPrincipal.AoExcluir(Sender: TObject);
var T: TPLTarefa; I: Integer; Id: string;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  T := Selecionada;
  if T = nil then Exit;
  if MessageDlg('Planejador', Format('Excluir a tarefa %s — %s? Os vínculos com ela também serão removidos.',
    [T.Id, T.Nome]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  I := FGantt.Selected;
  Id := '';
  if I + 1 < FDoc.Count then Id := FDoc[I + 1].Id
  else if I > 0 then Id := FDoc[I - 1].Id;
  FDoc.ExcluirTarefa(I);
  Recalcular(Id);
end;

procedure TPLJanelaPrincipal.AoSubir(Sender: TObject);
var T: TPLTarefa;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  T := Selecionada;
  if T = nil then Exit;
  FDoc.Mover(FGantt.Selected, -1);
  Recalcular(T.Id);
end;

procedure TPLJanelaPrincipal.AoDescer(Sender: TObject);
var T: TPLTarefa;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  T := Selecionada;
  if T = nil then Exit;
  FDoc.Mover(FGantt.Selected, 1);
  Recalcular(T.Id);
end;

procedure TPLJanelaPrincipal.AoAmpliar(Sender: TObject);
begin
  if FVistaRede then FRede.Zoom(1.25) else FGantt.ZoomBy(1.25);
end;

procedure TPLJanelaPrincipal.AoReduzir(Sender: TObject);
begin
  if FVistaRede then FRede.Zoom(0.8) else FGantt.ZoomBy(0.8);
end;

procedure TPLJanelaPrincipal.AoAjustar(Sender: TObject);
begin
  if FVistaRede then FRede.FitAll else FGantt.FitToRows;
end;

procedure TPLJanelaPrincipal.AoSobre(Sender: TObject);
begin
  MessageDlg('Sobre o Planejador',
    'Planejador ' + PL_VERSAO_APLICATIVO + #10 +
    'Plataforma EngenhariaArquitetura — primeira etapa da linha de produção.'#10#10 +
    'Gráfico de Gantt e caminho crítico com os componentes da suíte CHATGPT ' +
    '(AIProject e AIProjectCore).', mtInformation, [mbOK], 0);
end;

procedure TPLJanelaPrincipal.AoSelecionarLinha(Sender: TObject; ARow: Integer);
begin
  MostrarTarefa;
end;

procedure TPLJanelaPrincipal.AoEditarCelula(Sender: TObject; ARow, ACol: Integer;
  var AText: string; var Accept: Boolean);
var T: TPLTarefa; Err: string;
begin
  if FWorkflowReady and not PlanningAllowed then begin Accept := False; Exit; end;
  if (ARow < 0) or (ARow >= FDoc.Count) then begin Accept := False; Exit; end;
  T := FDoc[ARow];
  Err := '';
  case ACol of
    COL_NOME:
      begin
        if Trim(AText) = '' then Err := 'o nome da tarefa não pode ficar vazio'
        else begin T.Nome := Trim(AText); FDoc.MarcarModificado; end;
      end;
    COL_DURACAO:
      if not FDoc.DefinirDuracao(T, AText, Err) then Err := 'duração inválida: ' + Err;
    COL_PRED:
      if not FDoc.DefinirPredecessoras(T, AText, Err) then Err := 'predecessoras: ' + Err;
  end;
  Accept := Err = '';
  if Accept then Mensagem('') else Mensagem(T.Id + ' — ' + Err, True);
  { o Gantt grava o texto da celula depois deste evento: recalcula em seguida }
  Application.QueueAsyncCall(@RecalcularAssincrono, 0);
end;

function TPLJanelaPrincipal.AoDiaUtil(Sender: TObject; ADay: TDateTime): Boolean;
begin
  Result := FDoc.Calendario.IsWorkingDay(ADay);
end;

procedure TPLJanelaPrincipal.AoAlterarProjeto(Sender: TObject);
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  if FAtualizando then Exit;
  FDoc.Nome := FProjNome.Text;
  FDoc.Objetivo := FProjObjetivo.Text;
  if (Sender = FProjInicio) and (FProjInicio.Date > 0) and (Trunc(FProjInicio.Date) <> FDoc.Inicio) then
  begin
    FDoc.Inicio := Trunc(FProjInicio.Date);
    FDoc.MarcarModificado;
    FGantt.Origin := 0;
    Recalcular;
    Exit;
  end;
  FDoc.MarcarModificado;
  AtualizarTitulo;
end;

procedure TPLJanelaPrincipal.AoAplicarTarefa(Sender: TObject);
var
  T: TPLTarefa;
  Err: string;
  App: TPLAplicativo;
  Sit: TPLSituacao;
  Requested: TDateTime;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  if FAtualizando then Exit;
  T := Selecionada;
  if T = nil then Exit;
  Requested:=0;
  if Trim(FTarInicio.Text)<>'' then begin
    try Requested:=FTarInicio.Date; except on E: Exception do begin Mensagem('Data de início inválida',True); Exit; end; end;
    if Requested<=0 then begin Mensagem('Data de início inválida',True); Exit; end;
  end;
  App := T.Aplicativo;
  Sit := T.Situacao;
  if FTarApp.ItemIndex >= 0 then App := TPLAplicativo(FTarApp.ItemIndex);
  if FTarSituacao.ItemIndex >= 0 then Sit := TPLSituacao(FTarSituacao.ItemIndex);
  { Validar nome, duracao, dependencias e progresso antes de aplicar qualquer
    alteracao. Campos validos nao podem sobreviver a uma edicao invalida. }
  if not FDoc.AplicarEdicaoTarefa(T, FTarNome.Text, FTarDuracao.Text,
    FTarPred.Text, T.Responsavel, FTarNotas.Text, App, Sit,
    FTarProgresso.Value, Err) then
  begin
    Mensagem(T.Id + ' — ' + Err, True);
    Exit;
  end;
  T.InicioSolicitado:=Requested;
  ApplyExecutor(T,FTarResp.Text);
  Mensagem('');
  Recalcular(T.Id);
end;

procedure TPLJanelaPrincipal.AoTecla(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (FWorkflowView <> nil) and FWorkflowView.Visible then Exit;
  if not PlanningAllowed then Exit;
  if FGantt.Editing then Exit;
  if (Key = VK_ESCAPE) and (Shift = []) and (FEtapa <> 1) then
  begin
    ExibirEtapa(1);
    Key := 0;
    Exit;
  end;
  if (ActiveControl = FGantt) and (Key = VK_F2) and (Shift = []) and (Selecionada <> nil) then
  begin
    FGantt.EditCell(FGantt.Selected, COL_NOME);
    Key := 0;
  end;
end;

procedure TPLJanelaPrincipal.AoMostrar(Sender: TObject);
begin
  if not FWorkflowReady then begin
    FWorkflowReady := True;
    try
      if FWorkflowToken = '' then
        if not WFLoginDialog(FWorkflow,FWorkflowToken) then begin Close; Exit; end;
      WorkflowIdentityChanged(nil);
      if WFArg('--task') <> '' then begin
        WorkflowShow(nil);
        FWorkflowView.SelectTask(WFArg('--task'));
      end;
    except on E: Exception do begin ShowMessage(E.Message); FWorkflowToken := ''; Close; Exit; end; end;
  end;
  { a escala de tempo depende da largura final do grafico }
  Application.QueueAsyncCall(@AjustarAssincrono, 0);
end;

procedure TPLJanelaPrincipal.AjustarAssincrono(Data: PtrInt);
begin
  FGantt.FitToRows;
end;

procedure TPLJanelaPrincipal.AoFecharConsulta(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := ConfirmarDescartar;
end;

{ ---------------- vinculos e diagrama de rede ---------------- }

procedure TPLJanelaPrincipal.Selecionar(I: Integer);
begin
  if (I < 0) or (I >= FDoc.Count) then Exit;
  FGantt.Selected := I;
  if FRede.IndexOfId(FDoc[I].Id) >= 0 then FRede.Selected := FRede.IndexOfId(FDoc[I].Id);
  MostrarTarefa;
end;

procedure TPLJanelaPrincipal.PreencherRede;
var
  I, K, Sel: Integer;
  N: TAINetworkNode;
  T: TPLTarefa;
  R: TAICPMResult;
  Lk: TAITaskLink;
  Cap, Lag: string;
begin
  Sel := FGantt.Selected;
  FRede.BeginUpdate;
  try
    FRede.Clear;
    for I := 0 to FDoc.Count - 1 do
    begin
      T := FDoc[I];
      N := AINetworkNode(T.Id, T.Id + '  ' + T.Nome, 0);
      SetLength(N.Lines, 3);
      if T.Aplicativo = plaNenhum then N.Lines[0] := IfThen(T.Marco, 'Marco', 'Tarefa')
      else N.Lines[0] := PL_APLICATIVO_NOME[T.Aplicativo];
      if FCrono.Valido then
      begin
        R := FCrono.Resultado[I];
        N.Lines[1] := FmtData(R.Start) + '  ->  ' + FmtData(R.Finish);
        N.Lines[2] := 'Duração ' + FDoc.TextoDuracao(T) + '   Folga ' + FmtFolga(R.TotalSlack);
        N.Critical := R.Critical or FCrono.Conflito[I];
        if FCrono.Conflito[I] then N.Lines[2]:=N.Lines[2]+' — CONFLITO DE RECURSOS';
      end;
      N.AccentColor := IfThen(T.Marco, clPLMarinho, clPLPrimaria);
      N.Tag := I;
      FRede.AddNode(N);
    end;
    FRede.SetGroupTitle(0, Format('%s  (%d tarefas)', [FDoc.Nome, FDoc.Count]));
    if FCrono.Valido then
      for K := 0 to FCrono.Grafo.LinkCount - 1 do
      begin
        Lk := FCrono.Grafo.Links[K];
        Lag := AIFormatLag(Lk.Lag, PL_MINUTOS_POR_DIA, PL_MINUTOS_POR_SEMANA);
        if (Lk.LinkType = atlFS) and (Lag = '') then Cap := ''
        else Cap := AILinkTypeCode(Lk.LinkType) + Lag;
        FRede.AddLink(Lk.FromNode, Lk.ToNode, Cap);
      end;
  finally
    FRede.EndUpdate;
  end;
  if (Sel >= 0) and (Sel < FRede.NodeCount) then FRede.Selected := Sel;
  { como no MultiProject: reenquadra a rede depois de cada alteracao }
  if FVistaRede then FRede.FitAll;
end;

procedure TPLJanelaPrincipal.MostrarVinculos;
var T: TPLTarefa; I, J: Integer; Suc: TStringArray; Item: TAIPredecessorItem; S, Prev: string;
begin
  if FVincLista = nil then Exit;
  T := Selecionada;
  Prev := '';
  if FVincSucessora.ItemIndex >= 0 then Prev := FVincSucessora.Items[FVincSucessora.ItemIndex];
  FVincLista.Items.Clear;
  FVincSucessora.Items.Clear;
  if T = nil then Exit;
  for I := 0 to FDoc.Count - 1 do
    if FDoc[I] <> T then FVincSucessora.Items.Add(FDoc[I].Id + '  ' + FDoc[I].Nome);
  { sugere a tarefa logo abaixo, como o Ctrl+F2 }
  J := FDoc.IndiceDe(T.Id);
  if (J + 1 < FDoc.Count) then
    FVincSucessora.ItemIndex := FVincSucessora.Items.IndexOf(FDoc[J + 1].Id + '  ' + FDoc[J + 1].Nome)
  else if FVincSucessora.Items.Count > 0 then FVincSucessora.ItemIndex := 0;
  if (Prev <> '') and (FVincSucessora.Items.IndexOf(Prev) >= 0) then
    FVincSucessora.ItemIndex := FVincSucessora.Items.IndexOf(Prev);
  { entradas: predecessoras desta tarefa }
  for I := 0 to High(T.Predecessoras) do
  begin
    Item := T.Predecessoras[I];
    S := AIFormatPredecessor(Item, PL_MINUTOS_POR_DIA, PL_MINUTOS_POR_SEMANA);
    S := Copy(S, Length(Item.Id) + 1, MaxInt);
    if S = '' then S := 'TI';
    FVincLista.Items.Add(Format('%s -> %s   %s', [Item.Id, T.Id, S]));
  end;
  { saidas: tarefas que dependem desta }
  Suc := FDoc.Sucessoras(T.Id);
  for I := 0 to High(Suc) do
    for J := 0 to High(FDoc[FDoc.IndiceDe(Suc[I])].Predecessoras) do
    begin
      Item := FDoc[FDoc.IndiceDe(Suc[I])].Predecessoras[J];
      if not SameText(Item.Id, T.Id) then Continue;
      S := AIFormatPredecessor(Item, PL_MINUTOS_POR_DIA, PL_MINUTOS_POR_SEMANA);
      S := Copy(S, Length(Item.Id) + 1, MaxInt);
      if S = '' then S := 'TI';
      FVincLista.Items.Add(Format('%s -> %s   %s', [T.Id, Suc[I], S]));
    end;
  if FVincLista.Items.Count = 0 then FVincLista.Items.Add('(sem vínculos)');
end;

procedure TPLJanelaPrincipal.AoVincular(Sender: TObject);
var T: TPLTarefa; Alvo, Err: string; Lag: TAITaskLag;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  T := Selecionada;
  if (T = nil) or (FVincSucessora.ItemIndex < 0) then
  begin
    Mensagem('Selecione a tarefa e a sucessora.', True);
    Exit;
  end;
  Alvo := Copy(FVincSucessora.Items[FVincSucessora.ItemIndex], 1,
    Pos(' ', FVincSucessora.Items[FVincSucessora.ItemIndex]) - 1);
  Lag := AINoLag;
  if (Trim(FVincLatencia.Text) <> '') and not AITryParseLag(FVincLatencia.Text,
    PL_MINUTOS_POR_DIA, PL_MINUTOS_POR_SEMANA, Lag, Err) then
  begin
    Mensagem('Latência inválida: ' + Err, True);
    Exit;
  end;
  if FDoc.AdicionarVinculo(T.Id, Alvo, TAITaskLinkType(Max(0, FVincTipo.ItemIndex)), Lag, Err) then
  begin
    FVincLatencia.Text := '';
    Mensagem(Format('Vínculo %s -> %s criado.', [T.Id, Alvo]));
    Recalcular(T.Id);
  end
  else
    Mensagem(Format('%s -> %s: %s', [T.Id, Alvo, Err]), True);
end;

procedure TPLJanelaPrincipal.AoVincularProxima(Sender: TObject);
var I: Integer; Err: string;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  I := FGantt.Selected;
  if FDoc.VincularProxima(I, Err) then
  begin
    Mensagem(Format('Vínculo %s -> %s (TI) criado.', [FDoc[I].Id, FDoc[I + 1].Id]));
    Recalcular(FDoc[I + 1].Id);
  end
  else
    Mensagem(Err, True);
end;

procedure TPLJanelaPrincipal.AoDesvincular(Sender: TObject);
var T: TPLTarefa; N: Integer;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  T := Selecionada;
  if T = nil then Exit;
  N := FDoc.Desvincular(FGantt.Selected);
  Mensagem(Format('%s: %d vínculo(s) removido(s).', [T.Id, N]));
  Recalcular(T.Id);
end;

procedure TPLJanelaPrincipal.AoRemoverVinculo(Sender: TObject);
var S, De, Para: string; P: Integer; T: TPLTarefa;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  T := Selecionada;
  if (T = nil) or (FVincLista.ItemIndex < 0) then Exit;
  S := FVincLista.Items[FVincLista.ItemIndex];
  P := Pos(' -> ', S);
  if P = 0 then Exit;
  De := Copy(S, 1, P - 1);
  Para := Copy(S, P + 4, MaxInt);
  Para := Copy(Para, 1, Pos(' ', Para + ' ') - 1);
  if FDoc.RemoverVinculo(De, Para) then
  begin
    Mensagem(Format('Vínculo %s -> %s removido.', [De, Para]));
    Recalcular(T.Id);
  end;
end;

procedure TPLJanelaPrincipal.MostrarVista(ARede: Boolean);
begin
  FVistaRede := ARede;
  FRede.Visible := ARede;
  FGantt.Visible := not ARede;
  if Assigned(FBotaoRede) then FBotaoRede.Down := ARede;
  if Assigned(FBotaoGantt) then FBotaoGantt.Down := not ARede;
  if ARede then
  begin
    FRede.FitAll;
    Mensagem('Diagrama de rede: arraste de uma caixa até outra para ligar (Alt = início-início).');
  end
  else
    Mensagem('');
end;

procedure TPLJanelaPrincipal.AoVistaGantt(Sender: TObject);
begin
  ExibirEtapa(2);
  MostrarVista(False);
end;

procedure TPLJanelaPrincipal.AoVistaRede(Sender: TObject);
begin
  ExibirEtapa(3);
  MostrarVista(True);
end;

procedure TPLJanelaPrincipal.AoRedeSelecionar(Sender: TObject; ANode: Integer);
begin
  if FAtualizando or (ANode < 0) then Exit;
  FGantt.Selected := FRede.Node(ANode).Tag;
  MostrarTarefa;
end;

procedure TPLJanelaPrincipal.AoRedeLigar(Sender: TObject; AFromNode, AToNode: Integer; AAlt: Boolean);
var A, B, Err: string; Tipo: TAITaskLinkType;
begin
  if FWorkflowReady and not PlanningAllowed then Exit;
  A := FRede.Node(AFromNode).Id;
  B := FRede.Node(AToNode).Id;
  if AAlt then Tipo := atlSS else Tipo := atlFS;
  if FDoc.AdicionarVinculo(A, B, Tipo, AINoLag, Err) then
  begin
    Mensagem(Format('Vínculo %s -> %s (%s) criado.', [A, B, AILinkTypeCode(Tipo)]));
    Recalcular(B);
  end
  else
    Mensagem(Format('%s -> %s: %s', [A, B, Err]), True);
end;

procedure TPLJanelaPrincipal.AoRedeDuploClique(Sender: TObject; ANode: Integer);
begin
  if ANode < 0 then Exit;
  FGantt.Selected := FRede.Node(ANode).Tag;
  MostrarTarefa;
  if FTarNome.CanFocus then FTarNome.SetFocus;
end;


procedure TPLJanelaPrincipal.BuildWorkflow;
var I: Integer; Bar: TPanel; B: TButton; G,M: TMenuItem;
  procedure Entry(const Text: string; Action: TNotifyEvent);
  begin M := TMenuItem.Create(Menu); M.Caption := Text; M.OnClick := Action; G.Add(M); end;
begin
  FLegacyHost := TPanel.Create(Self); FLegacyHost.Parent := Self;
  FLegacyHost.Align := alClient; FLegacyHost.BevelOuter := bvNone;
  for I := ControlCount - 1 downto 0 do if Controls[I] <> FLegacyHost then Controls[I].Parent := FLegacyHost;
  FLegacyHost.Visible := False;
  FWorkflowView := TWorkflowPanel.Create(Self); FWorkflowView.Parent := Self;
  FWorkflowView.Align := alClient;
  FWorkflowView.OnOpenCAD := @WorkflowOpenCAD;
  FWorkflowView.OnIdentityChanged := @WorkflowIdentityChanged;
  Bar := TPanel.Create(Self); Bar.Parent := Self; Bar.Align := alTop; Bar.Height := 40;
  Bar.Color := RGBToColor(30,64,145);
  B := TButton.Create(Self); B.Parent := Bar; B.SetBounds(10,4,160,32); B.Caption := 'Planejador'; B.OnClick := @PlanningShow;
  B := TButton.Create(Self); B.Parent := Bar; B.SetBounds(180,4,160,32); B.Caption := 'Gestão de tarefas'; B.OnClick := @WorkflowShow;
  B := TButton.Create(Self); B.Parent := Bar; B.SetBounds(350,4,240,32); B.Caption := 'Enviar tarefa selecionada ao CAD'; B.OnClick := @SendSelectedTask;
  B := TButton.Create(Self); B.Parent := Bar; B.SetBounds(600,4,220,32); B.Caption := 'Aplicar retorno ao planejamento'; B.OnClick := @ApplyTaskReturn;
  G := TMenuItem.Create(Menu); G.Caption := 'Gestão'; Menu.Items.Add(G);
  Entry('Planejador',@PlanningShow); Entry('Tarefas e usuários',@WorkflowShow);
  Entry('Enviar tarefa ao aplicativo responsável',@SendSelectedTask); Entry('Aplicar retorno ao planejamento',@ApplyTaskReturn);
end;

function TPLJanelaPrincipal.PlanningAllowed: Boolean;
var U: TJSONObject;
begin
  Result := False;
  if FWorkflowToken = '' then Exit;
  try U := FWorkflow.User(FWorkflowToken); try Result := WFManager(U); finally U.Free; end;
  except Result := False; end;
end;

procedure TPLJanelaPrincipal.WorkflowIdentityChanged(Sender: TObject);
var I: Integer; Allowed: Boolean;
begin
  if Sender <> nil then FWorkflowToken := FWorkflowView.Token;
  Allowed := PlanningAllowed;
  for I := 0 to Menu.Items.Count-1 do Menu.Items[I].Visible := Allowed or (Menu.Items[I].Caption='Gestão') or (Menu.Items[I].Caption='A&juda') or (Menu.Items[I].Caption='&Setup');
  FLegacyHost.Enabled := Allowed;
  if Allowed then PlanningShow(nil) else WorkflowShow(nil);
end;

procedure TPLJanelaPrincipal.WorkflowShow(Sender: TObject);
begin
  try
    FLegacyHost.Visible := False; FWorkflowView.Visible := True;
    FWorkflowView.Setup(FWorkflow,FWorkflowToken); FWorkflowView.BringToFront;
  except on E: Exception do ShowMessage(E.Message); end;
end;

procedure TPLJanelaPrincipal.PlanningShow(Sender: TObject);
begin
  if not PlanningAllowed then begin ShowMessage('Este perfil acessa a gestão de tarefas, sem editar o planejamento completo.'); Exit; end;
  LoadResponsaveis; Recalcular; FWorkflowView.Visible := False; FLegacyHost.Visible := True;
  FLegacyHost.BringToFront;
end;

procedure TPLJanelaPrincipal.ApplyExecutor(T: TPLTarefa; const Display: string);
var A: TJSONArray;
begin
  if (FTarResp.ItemIndex<0) and (T.Responsavel<>'') then Exit;
  A:=FWorkflow.Users(FWorkflowToken);
  try
    T.ExecutorID:=''; T.Responsavel:=Display;
    PLResolverExecutor(T,A);
  finally A.Free; end;
end;

procedure TPLJanelaPrincipal.ResolveExecutors;
var A: TJSONArray; I: Integer;
begin
  if not FWorkflowReady or not PlanningAllowed then Exit;
  A:=FWorkflow.Users(FWorkflowToken);
  try
    for I:=0 to FDoc.Count-1 do
      if PLResolverExecutor(FDoc[I],A) then FDoc.MarcarModificado;
  finally A.Free; end;
end;

procedure TPLJanelaPrincipal.LoadResponsaveis;
var A: TJSONArray; I: Integer; Prev: string; WasUpdating: Boolean;
begin
  Prev := FTarResp.Text; WasUpdating := FAtualizando; FAtualizando := True;
  try
    A := FWorkflow.Users(FWorkflowToken);
    try
      FTarResp.Items.Clear; FTarResp.Items.Add('');
      for I := 0 to A.Count-1 do if A.Objects[I].Get('active',False) and (A.Objects[I].Get('role','') <> 'viewer') then FTarResp.Items.Add(PLRotuloExecutor(A.Objects[I]));
      FTarResp.ItemIndex := FTarResp.Items.IndexOf(Prev);
    finally A.Free; end;
  finally FAtualizando := WasUpdating; end;
end;

procedure TPLJanelaPrincipal.WorkflowOpenCAD(Sender: TObject);
begin
  if FWorkflowView.SelectedID = '' then Exit;
  try WFLaunch(ExtractFilePath(ParamStr(0))+'cad2d.exe',
    ['--workspace',FWorkflow.Path,'--session',FWorkflowToken,'--task',FWorkflowView.SelectedID]);
  except on E: Exception do ShowMessage(E.Message); end;
end;

procedure TPLJanelaPrincipal.SendSelectedTask(Sender: TObject);
var T: TPLTarefa; A,Tasks,Files: TJSONArray; I: Integer; Assignee,ID,Artifact,ExePath,TaskPkgPath: string;
begin
  if not PlanningAllowed then Exit;
  T := Selecionada;
  if T = nil then begin ShowMessage('Selecione uma tarefa no planejamento.'); Exit; end;
  if T.Aplicativo = plaNenhum then begin ShowMessage('Selecione o aplicativo responsável pela tarefa antes de enviar.'); Exit; end;
  AoAplicarTarefa(nil);
  if not SalvarEm(FArquivo) then Exit;
  ExePath := PLLocalizarExecutavel(T.Aplicativo, ExtractFilePath(ParamStr(0)));
  if ExePath = '' then
  begin
    ShowMessage('Aplicativo destino indisponível (' + PL_APLICATIVO_NOME[T.Aplicativo] + '). Verifique a instalação.');
    Exit;
  end;
  TaskPkgPath := ChangeFileExt(FArquivo, '') + '.' + T.Id + '.task.json';
  if FileExists(ChangeFileExt(TaskPkgPath, '') + '.return.json') then
  begin
    ShowMessage('Existe um retorno anterior neste caminho. Arquive-o antes de reenviar a tarefa.');
    Exit;
  end;
  try
    PLGerarPacoteTarefa(FDoc, FCrono, T, FArquivo, TaskPkgPath);
    if not SalvarEm(FArquivo) then
    begin
      ShowMessage('Não foi possível persistir a execução. A tarefa não será iniciada.');
      Exit;
    end;
  except
    on E: Exception do begin ShowMessage(E.Message); Exit; end;
  end;
  if T.Aplicativo <> plaCAD2D then
  begin
    try
      WFLaunch(ExePath, ['--task-pkg', TaskPkgPath, '--return-pkg',
        ChangeFileExt(TaskPkgPath, '') + '.return.json']);
      Mensagem('Pacote de tarefa despachado para ' + PL_APLICATIVO_NOME[T.Aplicativo] + ': ' + ExtractFileName(TaskPkgPath));
    except on E: Exception do ShowMessage(E.Message); end;
    Exit;
  end;
  Assignee := ''; ID := ''; Artifact := '';
  try
    A := FWorkflow.Users(FWorkflowToken);
    try for I := 0 to A.Count-1 do if SameText(A.Objects[I].Get('login',''),T.Responsavel) then Assignee := A.Objects[I].Get('id',''); finally A.Free; end;
    if Assignee = '' then raise EWorkflow.Create('Indique um usuário cadastrado como responsável pela tarefa.');
    Tasks := FWorkflow.Tasks(FWorkflowToken);
    try for I := 0 to Tasks.Count-1 do if SameFileName(Tasks.Objects[I].Get('source',''),ExpandFileName(FArquivo)) and (Tasks.Objects[I].Get('source_id','')=T.Id) then begin ID := Tasks.Objects[I].Get('id',''); Artifact := Tasks.Objects[I].Get('artifact',''); Break; end; finally Tasks.Free; end;
    ID := FWorkflow.SaveTask(FWorkflowToken,ID,T.Nome,T.Notas,Assignee,Artifact,ExpandFileName(FArquivo),T.Id);
    Files:=FDoc.ArquivosTarefa(T,FArquivo);
    try FWorkflow.SetPlanningData(FWorkflowToken,ID,Files,FDoc.CustoTarefa(T),FDoc.CustoTarefa(T,False)); finally Files.Free; end;
    WorkflowShow(nil); FWorkflowView.SelectTask(ID); WorkflowOpenCAD(nil);
  except on E: Exception do ShowMessage(E.Message); end;
end;

procedure TPLJanelaPrincipal.AoAcompanhamentoP3(Sender: TObject);
begin
  PLAbrirDialogoAcompanhamentoP3(Self, FDoc, FCrono);
  AtualizarTitulo;
end;

procedure TPLJanelaPrincipal.AoVincularObjetoP4(Sender: TObject);
var T: TPLTarefa;
begin
  T := Selecionada;
  if T = nil then begin ShowMessage('Selecione uma tarefa.'); Exit; end;
  if PLEditarObjetoTexturaP4(Self, FDoc, T) then
  begin
    MostrarTarefa;
    AtualizarTitulo;
    Mensagem('Objeto/textura vinculado à tarefa ' + T.Id);
  end;
end;

procedure TPLJanelaPrincipal.AoDespacharPacoteP2(Sender: TObject);
var T: TPLTarefa; D: TSaveDialog;
begin
  if not PlanningAllowed then Exit;
  T := Selecionada;
  if T = nil then begin ShowMessage('Selecione uma tarefa.'); Exit; end;
  D := TSaveDialog.Create(Self);
  try
    D.Filter := 'Pacote de Tarefa (*.task.json)|*.task.json';
    D.DefaultExt := 'task.json';
    D.FileName := T.Id + '.task.json';
    if not D.Execute then Exit;
    try
      PLGerarPacoteTarefa(FDoc, FCrono, T, FArquivo, D.FileName);
      MostrarTarefa;
      Mensagem('Pacote de tarefa salvo: ' + ExtractFileName(D.FileName));
    except on E: Exception do ShowMessage(E.Message); end;
  finally D.Free; end;
end;

procedure TPLJanelaPrincipal.AoVisualizarResultadosP2(Sender: TObject);
var
  T: TPLTarefa;
  W: TForm;
  M: TMemo;
  I, J: Integer;
  Data: TJSONData;
  A: TJSONArray;
  O: TJSONObject;
begin
  T := Selecionada;
  if T = nil then begin ShowMessage('Selecione uma tarefa.'); Exit; end;
  W := TForm.CreateNew(Self);
  try
    W.Caption := 'Resultados - ' + T.Nome;
    W.Width := 850;
    W.Height := 500;
    W.Position := poScreenCenter;
    M := TMemo.Create(W);
    M.Parent := W;
    M.Align := alClient;
    M.ReadOnly := True;
    M.WordWrap := False;
    M.ScrollBars := ssBoth;
    if Length(T.HistoricoRetorno) = 0 then M.Lines.Add('Nenhum retorno registrado.');
    for I := High(T.HistoricoRetorno) downto 0 do
    begin
      M.Lines.Add(T.HistoricoRetorno[I].DataHora + ' - ' + T.HistoricoRetorno[I].Situacao);
      M.Lines.Add(T.HistoricoRetorno[I].Mensagem);
      if T.HistoricoRetorno[I].OutputsJSON <> '' then
      begin
        Data := nil;
        try
          Data := GetJSON(T.HistoricoRetorno[I].OutputsJSON);
          if Data is TJSONArray then
          begin
            A := TJSONArray(Data);
            for J := 0 to A.Count - 1 do
              if A.Items[J] is TJSONObject then
              begin
                O := A.Objects[J];
                M.Lines.Add(O.Get('arquivo', ''));
                M.Lines.Add('SHA-256: ' + O.Get('hash', ''));
              end;
          end;
        except on E: Exception do M.Lines.Add('Histórico inválido: ' + E.Message); end;
        Data.Free;
      end
      else if T.HistoricoRetorno[I].SaidaArquivo <> '' then
      begin
        M.Lines.Add(T.HistoricoRetorno[I].SaidaArquivo);
        M.Lines.Add('SHA-256: ' + T.HistoricoRetorno[I].SaidaHash);
      end;
      M.Lines.Add('');
    end;
    W.ShowModal;
  finally W.Free; end;
end;

procedure TPLJanelaPrincipal.AoReceberRetornoP2(Sender: TObject);
var T: TPLTarefa; D: TOpenDialog;
begin
  if not PlanningAllowed then Exit;
  T := Selecionada;
  if T = nil then begin ShowMessage('Selecione uma tarefa.'); Exit; end;
  D := TOpenDialog.Create(Self);
  try
    D.Filter := 'Pacote de Retorno (*.return.json)|*.return.json';
    if not D.Execute then Exit;
    try
      PLProcessarRetornoTarefa(FDoc, T, D.FileName);
      MostrarTarefa;
      Recalcular(T.Id);
      Mensagem('Retorno processado para ' + T.Id);
    except on E: Exception do ShowMessage(E.Message); end;
  finally D.Free; end;
end;

procedure TPLJanelaPrincipal.AoAlternarMonitorRetornos(Sender: TObject);
begin
  if not PlanningAllowed then Exit;
  if FMonitorRetornos = nil then
  begin
    FMonitorRetornos := TTimer.Create(Self);
    FMonitorRetornos.Enabled := False;
    FMonitorRetornos.Interval := 15000;
    FMonitorRetornos.OnTimer := @AoMonitorRetornos;
  end;
  FMonitorRetornos.Enabled := not FMonitorRetornos.Enabled;
  if FMonitorRetornos.Enabled then Mensagem('Monitor de retornos ativo')
  else Mensagem('Monitor de retornos desativado');
end;

procedure TPLJanelaPrincipal.AoMonitorRetornos(Sender: TObject);
var
  I: Integer;
  T: TPLTarefa;
  ReturnPath: string;
begin
  if not PlanningAllowed then Exit;
  if (FArquivo = '') or FAtualizando then Exit;
  for I := 0 to FDoc.Count - 1 do
  begin
    T := FDoc[I];
    if T.ExecStatus <> 'em_execucao' then Continue;
    ReturnPath := ChangeFileExt(FArquivo, '') + '.' + T.Id + '.task.return.json';
    if FileExists(ReturnPath) then
    begin
      FMonitorRetornos.Enabled := False;
      Mensagem('Retorno disponível: ' + T.Nome + '. Use Verificar retornos disponíveis.');
      Exit;
    end;
  end;
end;

procedure TPLJanelaPrincipal.AoVerificarRetornosP2(Sender: TObject);
var
  I, Found: Integer;
  T: TPLTarefa;
  ReturnPath, ArchivePath: string;
  ArchiveId: TGUID;
begin
  if not PlanningAllowed then Exit;
  if FArquivo = '' then
  begin
    ShowMessage('Salve o planejamento antes de verificar retornos.');
    Exit;
  end;
  Found := 0;
  for I := 0 to FDoc.Count - 1 do
  begin
    T := FDoc[I];
    if T.ExecStatus <> 'em_execucao' then Continue;
    ReturnPath := ChangeFileExt(FArquivo, '') + '.' + T.Id + '.task.return.json';
    if not FileExists(ReturnPath) then Continue;
    if MessageDlg('Retorno disponível', 'Importar retorno da tarefa ' + T.Nome + '?',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Continue;
    try
      PLProcessarRetornoTarefa(FDoc, T, ReturnPath);
      Inc(Found);
      if SalvarEm(FArquivo) then
      begin
        if CreateGUID(ArchiveId) = 0 then
        begin
          ArchivePath := ReturnPath + '.' + GUIDToString(ArchiveId) + '.archived';
          if not FileExists(ArchivePath) then
            if not RenameFile(ReturnPath, ArchivePath) then
              ShowMessage('Retorno salvo no projeto, mas não foi possível arquivar: ' + ReturnPath);
        end;
      end;
    except on E: Exception do ShowMessage(T.Id + ': ' + E.Message); end;
  end;
  if Found > 0 then
  begin
    MostrarTarefa;
    Recalcular('');
  end;
  Mensagem(IntToStr(Found) + ' retorno(s) processado(s).');
end;

procedure TPLJanelaPrincipal.ApplyTaskReturn(Sender: TObject);
var T: TJSONObject; Tar: TPLTarefa; I: Integer;
begin
  if not PlanningAllowed then Exit;
  if FWorkflowView.SelectedID = '' then Exit;
  try
    T := FWorkflow.Task(FWorkflowToken,FWorkflowView.SelectedID);
    try
      if not SameFileName(T.Get('source',''),ExpandFileName(FArquivo)) then raise EWorkflow.Create('Abra o projeto de origem antes de aplicar o retorno.');
      I := FDoc.IndiceDe(T.Get('source_id',''));
      if I < 0 then raise EWorkflow.Create('Tarefa de origem não encontrada');
      if MessageDlg('Aplicar retorno','Atualizar progresso, situação e notas da tarefa selecionada?',mtConfirmation,[mbYes,mbNo],0) <> mrYes then Exit;
      Tar := FDoc[I];
      if T.Find('files')<>nil then FDoc.DefinirArquivos(Tar,T.Arrays['files']);
      Tar.Progresso := T.Get('progress',0);
      if T.Get('state','')='concluida' then Tar.Situacao := plsConcluida
      else if T.Get('state','')='pendente' then Tar.Situacao := plsAFazer else Tar.Situacao := plsEmAndamento;
      Tar.Notas := Tar.Notas + LineEnding + 'Retorno CAD — arquivo: '+T.Get('artifact','');
      if T.Arrays['history'].Count > 0 then Tar.Notas := Tar.Notas+LineEnding+T.Arrays['history'].Objects[T.Arrays['history'].Count-1].Get('text','');
      FDoc.Modificado := True; MostrarTarefa; Recalcular(Tar.Id);
      Mensagem('Retorno aplicado. Salve o planejamento para persistir.');
    finally T.Free; end;
  except on E: Exception do ShowMessage(E.Message); end;
end;

end.
