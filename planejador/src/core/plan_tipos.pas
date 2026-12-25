unit plan_tipos;

{ Planejador - tipos basicos: tarefa, aplicativo responsavel e situacao.
  Parte da plataforma EngenhariaArquitetura (docs/Planejador.md). }

{$mode objfpc}{$H+}

interface

uses
  SysUtils, aiprojectduration, aitaskgraph, plan_recursos;

type
  { aplicativo da plataforma que executa a tarefa (RFP-004) }
  TPLAplicativo = (plaNenhum, plaCAD2D, plaMaquete3D, plaCriadorCenas,
    plaEletrica3D, plaSimuEletrica, plaSimuTubulacoes);

  TPLSituacao = (plsAFazer, plsEmAndamento, plsConcluida);

  TPLTexturaVinculo = record
    TexturaId: string;
    Destino: string; // 'objeto' ou 'face'
    FaceId: string;
    Versao: string;
  end;
  TPLTexturaVinculos = array of TPLTexturaVinculo;

  TPLRetornoRegistro = record
    DataHora: string;
    Situacao: string;
    SaidaArquivo: string;
    SaidaHash: string;
    ReturnHash: string;
    OutputsJSON: string;
    Mensagem: string;
  end;
  TPLRetornoRegistros = array of TPLRetornoRegistro;

  TPLBaselineItem = record
    TaskId: string;
    Inicio: TDateTime;
    Termino: TDateTime;
    CustoCentavos: Int64;
  end;
  TPLBaselineItems = array of TPLBaselineItem;

  TPLTarefa = class
  public
    Id: string;
    Nome: string;
    Responsavel: string; // login do executor (compatibilidade)
    ExecutorID, ExecutorNome: string;
    InicioSolicitado: TDateTime; // 0 = automático; início não anterior à data
    Notas: string;
    Alocacoes: TPLAlocacoes;
    Custos: TPLCustos;
    Duracao: TAIDuration;
    Marco: Boolean;
    Aplicativo: TPLAplicativo;
    Situacao: TPLSituacao;
    Progresso: Integer;               // 0..100
    Predecessoras: TAIPredecessorItems;
    ExecStatus: string;               // P2: bloqueada, pronta, em_execucao, em_revisao, concluida, falhou, desatualizada
    ExecutionId: string;
    EntradasHash: string;             // P2: hash das entradas na última execução
    ObjetoId: string;                 // P4: object_id da Maquete 3D
    Texturas: TPLTexturaVinculos;     // P4: skins vinculadas por objeto ou face
    HistoricoRetorno: TPLRetornoRegistros;
    constructor Create(const AId, ANome: string);
    procedure Assign(Source: TPLTarefa);
  end;

const
  { nomes exibidos na tela }
  PL_APLICATIVO_NOME: array[TPLAplicativo] of string = (
    'Nenhum', 'CAD Arquitetônico 2D', 'Maquete 3D', 'Criador de Cenas',
    'Elétrica 3D', 'SimuEletrica', 'SimuTubulações');
  { codigos usados no contrato de tarefa (docs/Integracoes.md) }
  PL_APLICATIVO_CODIGO: array[TPLAplicativo] of string = (
    '', 'CAD2D', 'Maquete3D', 'CriadorCenas', 'Eletrica3D', 'SimuEletrica',
    'SimuTubulacoes');

  PL_SITUACAO_NOME: array[TPLSituacao] of string = (
    'A fazer', 'Em andamento', 'Concluída');
  PL_SITUACAO_CODIGO: array[TPLSituacao] of string = (
    'a_fazer', 'em_andamento', 'concluida');

  PL_MINUTOS_POR_DIA = AI_DEFAULT_MINUTES_PER_DAY;    // 8 h
  PL_MINUTOS_POR_SEMANA = AI_DEFAULT_MINUTES_PER_WEEK; // 40 h

function PLAplicativoDeCodigo(const S: string): TPLAplicativo;
function PLSituacaoDeCodigo(const S: string): TPLSituacao;

implementation

function PLAplicativoDeCodigo(const S: string): TPLAplicativo;
var A: TPLAplicativo;
begin
  for A := Low(A) to High(A) do
    if SameText(Trim(S), PL_APLICATIVO_CODIGO[A]) then Exit(A);
  Result := plaNenhum;
end;

function PLSituacaoDeCodigo(const S: string): TPLSituacao;
var A: TPLSituacao;
begin
  for A := Low(A) to High(A) do
    if SameText(Trim(S), PL_SITUACAO_CODIGO[A]) then Exit(A);
  Result := plsAFazer;
end;

constructor TPLTarefa.Create(const AId, ANome: string);
begin
  inherited Create;
  Id := AId;
  Nome := ANome;
  Duracao := AIMakeDuration(PL_MINUTOS_POR_DIA, aduDay);
  Aplicativo := plaNenhum;
  Situacao := plsAFazer;
  Progresso := 0;
  Predecessoras := nil;
  ExecStatus := 'pronta';
  ExecutionId := '';
  EntradasHash := '';
  ObjetoId := '';
  Texturas := nil;
  HistoricoRetorno := nil;
end;

procedure TPLTarefa.Assign(Source: TPLTarefa);
begin
  Id := Source.Id;
  Nome := Source.Nome;
  Responsavel := Source.Responsavel;
  ExecutorID := Source.ExecutorID; ExecutorNome := Source.ExecutorNome;
  InicioSolicitado := Source.InicioSolicitado;
  Notas := Source.Notas;
  Alocacoes := Copy(Source.Alocacoes);
  Custos := Copy(Source.Custos);
  Duracao := Source.Duracao;
  Marco := Source.Marco;
  Aplicativo := Source.Aplicativo;
  Situacao := Source.Situacao;
  Progresso := Source.Progresso;
  Predecessoras := Copy(Source.Predecessoras);
  ExecStatus := Source.ExecStatus;
  ExecutionId := Source.ExecutionId;
  EntradasHash := Source.EntradasHash;
  ObjetoId := Source.ObjetoId;
  Texturas := Copy(Source.Texturas);
  HistoricoRetorno := Copy(Source.HistoricoRetorno);
end;

end.
