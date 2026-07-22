HA$PBExportHeader$es.sra
$PBExportComments$Generated Application Object
forward
global type es from application
end type
global dc_uo_transacao sqlca
global dynamicdescriptionarea sqlda
global dynamicstagingarea sqlsa
global error error
global message message
end forward

global variables
String gvs_Path_Exportacao

dc_uo_Aplicacao gvo_Aplicacao

uo_Parametro       gvo_Parametro 

Long gnr_arquivo  = 0
Long gvl_nr_arquivo = 0
Long gvl_UltimoLog = 0
Long gvl_UltimoLogFis = 0
Long gvl_UltimoLogFin = 0
Long gvl_UltimoSeqLanc_C4 = 0
Long gvl_Grupo_Exec_Vtex = 0
Long gl_cd_filial

Decimal gvdc_valor

String gvs_ambiente_sap = ''
String gvs_tpDoc
String gvs_tpDoc2
String gvs_Log = ''
String gvs_Log_Geral = ''
String gvs_Log_Fis = ''
String gvs_Log_Fin = ''
String gvs_gerou_ident_arquivo = 'N'
String gvs_Ecommerce = ''
String gvs_usuario_fechamento
String gvs_ws001_matricula

Boolean gvb_Auto = False
Boolean gvb_Carrega_Contas_Mult = True
Boolean gvb_Exp_Auto
Boolean gvb_Erro_Validar_Versao  = False

dc_uo_transacao gtr_Gati
dc_uo_transacao gtr_RH
dc_uo_transacao gtr_Intranet
dc_uo_transacao gtr_PP
dc_uo_transacao gtr_Mult
dc_uo_transacao gtr_Clamed

// nao... dc_uo_transacao SQLCA_CONSULTA

String gvs_somente_controlado

String gvs_Dir_AnaliseXML, gvs_Dir_AnaliseXML_Erro		
end variables

global type es from application
string appname = "es"
end type
global es es

type variables
uo_ge530_log_hist_tarefa	io_Log_Hist
String is_Host_Name_Computer
String is_Host_Name_NaoMult = "CIA-196"

PRIVATE:
	Boolean	ivb_monitoramento_ativo = False
	CONSTANT Long il_proxy_rest_kafka = 1
end variables

forward prototypes
public subroutine af_desconecta_bancos ()
public subroutine af_executa_interface_cliente (string ps_parametros)
public subroutine af_executa_interface_saldo_vtex_simult (string ps_parametros)
public subroutine af_executa_interface_prod_vtex ()
public subroutine af_executa_interface_vtex_sld_principal ()
public subroutine af_executa_interface_vtex_saldo_site_sm (string ps_parametros)
public subroutine af_executa_interface_vtex_saldo_site ()
public subroutine af_executa_interface_vtex_preco ()
public subroutine af_executa_interface_saldo_vtex (string ps_parametros)
public subroutine af_executa_interface_vtex_nossas_lojas ()
public function boolean af_verifica_conexao_base ()
public subroutine af_executa_interface_ifood_prd_principal ()
public subroutine af_executa_interface_ifood_prd (string ps_parametros)
public subroutine af_executa_interface_vtex_dev_ped ()
public subroutine af_executa_interface_ifood_pedido ()
public subroutine af_executa_interface_ifood_status ()
public subroutine af_executa_interface_kill (long pl_cd_interface)
public subroutine af_executa_interface_vmpay ()
public subroutine af_exec_ifood_feed (string ps_parametros)
public subroutine af_exec_ifood_feed_principal ()
public subroutine af_exec_vtex_limpar_log ()
public subroutine af_exec_vtex_receita ()
public subroutine af_executa_interface_vtex_pedido_status (string ps_rede)
public subroutine af_executa_interface_vtex_sld_rede_sm (string ps_parametros)
public subroutine af_exec_vtex_rastreio ()
public subroutine af_exec_consulta_remedio_produtos ()
public subroutine af_exec_consulta_remedio_pedidos ()
public subroutine af_exec_consulta_remedio_status ()
public subroutine af_exec_vtex_pedido_status_rapido (string ps_rede)
public subroutine af_diretorio_analise_xml ()
public subroutine af_executa_interface_vtex_pedido (string ps_rede)
public subroutine af_executa_interface_vtex_sld_rede (string ps_tipo)
public subroutine af_exec_vtex_derma ()
public function string af_ajusta_tarefa_sap (string ps_parametros)
public function boolean af_exec_app_log (string as_id_execucao, boolean ab_exec_okay, ref string as_log)
public subroutine af_executa_interface_sap (string ps_id_execucao, string ps_parametros)
end prototypes

public subroutine af_desconecta_bancos ();// Conex$$HEX1$$e300$$ENDHEX$$o com o banco Oracle - Dados M$$HEX1$$f300$$ENDHEX$$veis Gati
if IsValid(gtr_Gati) Then
	If (gtr_Gati.of_isconnected()) Then gtr_Gati.Of_Disconnect()
	Destroy(gtr_Gati)
End If


// Conex$$HEX1$$e300$$ENDHEX$$o com o banco Oracle - RH
if IsValid(gtr_RH) Then 
	If (gtr_RH.of_isconnected()) Then gtr_RH.Of_Disconnect()
	Destroy(gtr_RH)
End If

// Conex$$HEX1$$e300$$ENDHEX$$o com o banco Intranet
if IsValid(gtr_Intranet) Then 
	If (gtr_Intranet.of_isconnected()) Then gtr_Intranet.Of_Disconnect()
	Destroy(gtr_Intranet)
End If

// Conex$$HEX1$$e300$$ENDHEX$$o com o banco PP
if IsValid(gtr_PP) Then 
	If (gtr_PP.of_isconnected()) Then gtr_PP.Of_Disconnect()
	Destroy(gtr_PP)
End If

// Conex$$HEX1$$e300$$ENDHEX$$o com o banco Mult
if IsValid(gtr_Mult) Then
	If (gtr_Mult.of_isconnected()) Then gtr_Mult.Of_Disconnect()
	Destroy(gtr_Mult)
End If
end subroutine

public subroutine af_executa_interface_cliente (string ps_parametros);long ll_pos1
string ls_param, ls_nome_janela, ls_cd_ambiente
long ll_nr_atualizacao

ls_param = gf_replace(ps_parametros,'/CLIX/','',0)

ll_pos1 = pos(ls_param, '/')
ls_cd_ambiente = Mid(ls_param, 1, ll_pos1 -1 )

ls_param = gf_replace(ls_param, ls_cd_ambiente + '/','',0)

ll_pos1 = pos(ls_param, '/')
ll_nr_atualizacao = long(Mid(ls_param, 1, ll_pos1 -1 ))

ls_param = gf_replace(ls_param, string(ll_nr_atualizacao) + '/','',0)

ls_nome_janela = Mid(ls_param, 1)

dc_w_MDI.Title = ls_nome_janela
this.DisplayName = ls_nome_janela

//uo_el100_sap_cliente luo_cliente
//luo_cliente = create uo_el100_sap_cliente
//luo_cliente.of_processa_envio_cliente( ls_cd_ambiente, ll_nr_atualizacao)
//Destroy(luo_cliente)
//

end subroutine

public subroutine af_executa_interface_saldo_vtex_simult (string ps_parametros);long ll_pos1,ll_pos2
long ll_cd_filial

string ls_msg, ls_param, ls_nome_janela
string ls_id_rede

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_param = gf_replace(ps_parametros,'/VXSM/','',0)

ll_pos1 = pos(ls_param, '/',1)
ll_cd_filial = long( Mid( ls_param, 1, ll_pos1 - 1 ) )

ll_pos1++

ll_pos2 = pos(ls_param, '/', ll_pos1)
ls_id_rede = Mid( ls_param, ll_pos1, ll_pos2 - ll_pos1)

ll_pos2++
ls_nome_janela = Mid( ls_param, ll_pos2 ) 

//If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then Halt Close

dc_w_MDI.Title = ls_nome_janela

uo_ge501_integracao_vtex luo_interface

luo_interface = create uo_ge501_integracao_vtex

luo_interface.of_processa_saldo_filial( ll_cd_filial, ls_id_rede )

Destroy(luo_interface)
	
end subroutine

public subroutine af_executa_interface_prod_vtex ();long ll_pos1,ll_pos2
long ll_cd_filial

string ls_msg, ls_param, ls_nome_janela
string ls_id_rede

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_nome_janela = 'Interface VTEX - Atualiza$$HEX2$$e700e300$$ENDHEX$$o de Produtos'

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then Halt Close

dc_w_MDI.Title = ls_nome_janela

uo_ge501_integracao_vtex luo_interface

luo_interface = create uo_ge501_integracao_vtex

luo_interface.of_processa_integracao_vtex( 0 )

Destroy(luo_interface)

SQLCa.Exibe_Notificacao = False
gf_atualiza_data_execucao_tarefa(91,True)
end subroutine

public subroutine af_executa_interface_vtex_sld_principal ();string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_Janela = "Interface VTEX - Atualiza$$HEX2$$e700e300$$ENDHEX$$o Saldo Principal"
If gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then Halt Close
dc_w_MDI.Title = ls_Janela

uo_ge501_integracao_vtex luo_vtex
luo_vtex = create uo_ge501_integracao_vtex
luo_vtex.of_processa_integracao_vtex( 11 )
destroy(luo_vtex)

gf_atualiza_data_execucao_tarefa(97,True)
	
end subroutine

public subroutine af_executa_interface_vtex_saldo_site_sm (string ps_parametros);long ll_pos1,ll_pos2
long ll_cd_filial

string ls_msg, ls_param, ls_nome_janela
string ls_id_rede

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_param = gf_replace(ps_parametros,'/VXSS/','',0)

ll_pos1 = pos(ls_param, '/',1)
ll_cd_filial = long( Mid( ls_param, 1, ll_pos1 - 1 ) )

ll_pos1++

ll_pos2 = pos(ls_param, '/', ll_pos1)
ls_id_rede = Mid( ls_param, ll_pos1, ll_pos2 - ll_pos1)

ll_pos2++
ls_nome_janela = Mid( ls_param, ll_pos2 ) 

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then Halt Close

dc_w_MDI.Title = ls_nome_janela

uo_ge501_integracao_vtex luo_interface

luo_interface = create uo_ge501_integracao_vtex

luo_interface.of_processa_saldo_site( ll_cd_filial, ls_id_rede )

Destroy(luo_interface)
	
end subroutine

public subroutine af_executa_interface_vtex_saldo_site ();boolean lb_executando = false
string ls_nome_janela, ls_nr_exportacao_saldo
long ll_qt_total, ll_for

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

// LOJAS SIMULTANEAS
Select vl_parametro 
into :ls_nr_exportacao_saldo
from parametro_geral
where cd_parametro = 'NR_EXPORTACAO_VTEX_SALDO';

if sqlca.sqlcode = -1 then
	messagebox('Aten$$HEX2$$e700e300$$ENDHEX$$o', this.classname( ) + 'Fun$$HEX2$$e700e300$$ENDHEX$$o: af_executa_interface_vtex_saldo_site ~n' + 'Problemas ao consultar a tabela "parametro_geral": ~nErro: ' + sqlca.sqlerrtext)
	Halt close
end if

ll_qt_total = long(ls_nr_exportacao_saldo)

for ll_for = 1 to ll_qt_total
	
	ls_nome_janela = "EX - INTERFACE SALDO SITE VTEX [" + String(ll_for) + "]"
	If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then 
		lb_executando=True
		Exit
	end if
	
next

If lb_executando = True Then Halt Close

uo_ge501_integracao_vtex luo_saldo

luo_saldo = create uo_ge501_integracao_vtex

luo_saldo.of_processa_integracao_vtex( 16, '')

destroy(luo_saldo)

gf_atualiza_data_execucao_tarefa(87,True)
end subroutine

public subroutine af_executa_interface_vtex_preco ();string ls_id_rede
string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_Janela = "Interface VTEX - Atualiza$$HEX2$$e700e300$$ENDHEX$$o de Pre$$HEX1$$e700$$ENDHEX$$os"
If gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then Halt Close
dc_w_MDI.Title = ls_Janela

uo_ge501_integracao_vtex luo_interface
luo_interface = create uo_ge501_integracao_vtex

luo_interface.of_processa_integracao_vtex( 4, ls_id_rede, 0)

Destroy(luo_interface)

SQLCa.Exibe_Notificacao = False
gf_atualiza_data_execucao_tarefa(92,True)
	
end subroutine

public subroutine af_executa_interface_saldo_vtex (string ps_parametros);boolean lb_executando = false
string ls_nome_janela, ls_nr_exportacao_saldo, lvs_Procedimento
long ll_qt_total, ll_for
Integer li_Tarefa

String ls_param

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_param = gf_replace(ps_parametros,'/VXSA/','',0)

If Not IsNumber(ls_param) or Long(ls_param) > 999 or Trim(ls_param) = '' Then
	Messagebox("Aten$$HEX2$$e700e300$$ENDHEX$$o", "Agendamento configurado errado, tarefa [87].~r" + "Exemplo: VV /AUTO /VXSA001, 001 representa o grupo de lojas.")
	Halt Close
End If

gvl_Grupo_Exec_Vtex = Long(ls_param)

lvs_Procedimento = "EX - INTERFACE SALDO VTEX - GRUPO: (" +String(gvl_Grupo_Exec_Vtex) +  ")"
If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then Halt Close
dc_w_MDI.Title = lvs_Procedimento

// LOJAS SIMULTANEAS
Select vl_parametro 
into :ls_nr_exportacao_saldo
from parametro_geral
where cd_parametro = 'NR_EXPORTACAO_VTEX_SALDO';

if sqlca.sqlcode = -1 then
	messagebox('Aten$$HEX2$$e700e300$$ENDHEX$$o', this.classname( ) + 'Fun$$HEX2$$e700e300$$ENDHEX$$o: af_executa_interface_saldo_vtex ~n' + 'Problemas ao consultar a tabela "parametro_geral": ~nErro: ' + sqlca.sqlerrtext)
	Halt close
end if

ll_qt_total = long(ls_nr_exportacao_saldo)

for ll_for = 1 to ll_qt_total
	
	ls_nome_janela = "EX - INTERFACE SALDO VTEX - GRUPO: (" +String(gvl_Grupo_Exec_Vtex) +  ") - [" + String(ll_for) + "]"
	If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then 
		lb_executando=True
		Exit
	end if
	
next

If lb_executando = True Then Halt Close

uo_ge501_integracao_vtex luo_saldo

luo_saldo = create uo_ge501_integracao_vtex

luo_saldo.of_processa_integracao_vtex( 5, '')

destroy(luo_saldo)

//87	EX - VTEX [SALDO] - 001
//98	EX - VTEX [SALDO] - 002
//99	EX - VTEX [SALDO] - 003
//100	EX - VTEX [SALDO] - 004
//101	EX - VTEX [SALDO] - 005
//102	EX - VTEX [SALDO] - 006

Choose Case gvl_Grupo_Exec_Vtex
	Case 1; li_Tarefa = 87
	Case 2; li_Tarefa = 98
	Case 3; li_Tarefa = 99
	Case 4; li_Tarefa = 100
	Case 5; li_Tarefa = 101
	Case 6; li_Tarefa = 102
	Case Else
		li_Tarefa = 87
End Choose

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False		
	gf_atualiza_data_execucao_tarefa(li_Tarefa,True)
End If

end subroutine

public subroutine af_executa_interface_vtex_nossas_lojas ();string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_Janela = "Interface VTEX - Atualiza$$HEX2$$e700e300$$ENDHEX$$o Nossas Lojas"
If gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then Halt Close
dc_w_MDI.Title = ls_Janela

uo_ge501_integracao_vtex luo_interface
luo_interface = create uo_ge501_integracao_vtex
luo_interface.of_processa_integracao_vtex(13)
Destroy(luo_interface)

gf_atualiza_data_execucao_tarefa(103,True)	
end subroutine

public function boolean af_verifica_conexao_base ();Datetime lvdh_date

Boolean lvb_Ok

If SQLCa.Of_IsConnected( ) Then
	select getdate()
	Into :lvdh_date
	From parametro
	Using SQLCa;
	
	lvb_Ok = (SQLCa.SQLCode <> -1)
		
	If Not lvb_Ok Then
		SQLCA.of_logdberror(gvo_aplicacao.ivi_log, 'Conex$$HEX1$$e300$$ENDHEX$$o com banco de dados foi desconectada.')
		SQLCa.Of_Disconnect( )
		lvb_Ok = gvo_aplicacao.Of_Connect( )
	End If
Else
	lvb_Ok = gvo_aplicacao.Of_Connect( )
End If

Return lvb_Ok
end function

public subroutine af_executa_interface_ifood_prd_principal ();String ls_nome_janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_nome_janela = 'Interface IFOOD - Produtos'

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then Halt Close

dc_w_MDI.Title = ls_nome_janela

uo_ge505_integracao_ifood luo
luo = create uo_ge505_integracao_ifood
luo.of_processa_integracao_ifood( 2 )

Destroy(luo)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	gf_atualiza_data_execucao_tarefa(106,True)
ENd if

Halt Close
end subroutine

public subroutine af_executa_interface_ifood_prd (string ps_parametros);long ll_pos1,ll_pos2
long ll_cd_filial

string ls_msg, ls_param, ls_nome_janela
string ls_id_rede

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_param = gf_replace(ps_parametros,'/IFPR/','',0)

ll_pos1 = pos(ls_param, '/',1)
ll_cd_filial = long( Mid( ls_param, 1, ll_pos1 - 1 ) )

ll_pos1++

ll_pos2 = pos(ls_param, '/', ll_pos1)
ls_id_rede = Mid( ls_param, ll_pos1, ll_pos2 - ll_pos1)

ll_pos2++
ls_nome_janela = Mid( ls_param, ll_pos2 ) 

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then Halt Close

dc_w_MDI.Title = ls_nome_janela

uo_ge505_produto luo_interface
luo_interface = create uo_ge505_produto
luo_interface.of_processa_atualizacao_produto( ll_cd_filial, ls_id_rede ,0)

Destroy(luo_interface)
	
end subroutine

public subroutine af_executa_interface_vtex_dev_ped ();string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_Janela = "Interface VTEX - Devolu$$HEX2$$e700e300$$ENDHEX$$o Pedido"
If gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then Halt Close
dc_w_MDI.Title = ls_Janela

uo_ge501_integracao_vtex luo_interface
luo_interface = create uo_ge501_integracao_vtex
luo_interface.of_processa_integracao_vtex( 17)
Destroy(luo_interface)

gf_atualiza_data_execucao_tarefa(108,True)	
end subroutine

public subroutine af_executa_interface_ifood_pedido ();string ls_nome_janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_nome_janela = "Interface IFOOD - Atualiza$$HEX2$$e700e300$$ENDHEX$$o Pedidos"

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then 
	Halt Close
End If

dc_w_MDI.Title = ls_nome_janela

uo_ge505_integracao_ifood luo_interface
luo_interface = create uo_ge505_integracao_ifood

//Executa interface de pedidos
luo_interface.of_processa_integracao_ifood( 0 )

Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	gf_atualiza_data_execucao_tarefa(107,True)
End If
end subroutine

public subroutine af_executa_interface_ifood_status ();string ls_nome_janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

// IMPORTANTE: ESTE NOME DE JANELA $$HEX1$$c900$$ENDHEX$$ UTILIZADO TAMB$$HEX1$$c900$$ENDHEX$$M NA INTERFACE DE PEDIDO
// DA VTEX
ls_nome_janela = "Interface IFOOD - Atualiza$$HEX2$$e700e300$$ENDHEX$$o Status"

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then 
	Halt Close
End If

dc_w_MDI.Title = ls_nome_janela

uo_ge505_integracao_ifood luo_interface
luo_interface = create uo_ge505_integracao_ifood

//Executa interface de pedidos
luo_interface.of_processa_integracao_ifood( 12 )

Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	gf_atualiza_data_execucao_tarefa(110,True)
End If
end subroutine

public subroutine af_executa_interface_kill (long pl_cd_interface);uo_ge510_interface_kill luo_kill

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

luo_kill = create uo_ge510_interface_kill

luo_kill.of_executar( )

SQLCa.Exibe_Notificacao = False
gf_atualiza_data_execucao_tarefa(pl_cd_interface,True)

Destroy(luo_kill)
end subroutine

public subroutine af_executa_interface_vmpay ();uo_ge514_integracao_vmpay luo_vmpay

luo_vmpay = create uo_ge514_integracao_vmpay

luo_vmpay.of_processa_integracao( 0 )

gf_atualiza_data_execucao_tarefa(124,True)

Destroy(uo_ge514_integracao_vmpay)
end subroutine

public subroutine af_exec_ifood_feed (string ps_parametros);long ll_pos1,ll_pos2
long ll_cd_filial

string ls_msg, ls_param, ls_nome_janela
string ls_id_rede

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_param = gf_replace(ps_parametros,'/IFFD/','',0)

ll_pos1 = pos(ls_param, '/',1)
ll_cd_filial = long( Mid( ls_param, 1, ll_pos1 - 1 ) )

ll_pos1++

ll_pos2 = pos(ls_param, '/', ll_pos1)
ls_id_rede = Mid( ls_param, ll_pos1, ll_pos2 - ll_pos1)

ll_pos2++
ls_nome_janela = Mid( ls_param, ll_pos2 ) 

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then Halt Close

dc_w_MDI.Title = ls_nome_janela

uo_ge505_pedido_feed luo_interface
luo_interface = create uo_ge505_pedido_feed
luo_interface.of_processa_atualizacao_pedido(ls_id_rede, ll_cd_filial)

Destroy(luo_interface)
	
end subroutine

public subroutine af_exec_ifood_feed_principal ();String ls_nome_janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_nome_janela = 'Interface IFOOD - FEED'

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then Halt Close

dc_w_MDI.Title = ls_nome_janela

uo_ge505_integracao_ifood luo
luo = create uo_ge505_integracao_ifood
luo.of_processa_integracao_ifood( 7 )

Destroy(luo)

SQLCa.Exibe_Notificacao = False
gf_atualiza_data_execucao_tarefa(127,True)
end subroutine

public subroutine af_exec_vtex_limpar_log ();String ls_nome_janela
String ls_log

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_nome_janela = 'Ecommerce - Excluir Log'

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then Halt Close

dc_w_MDI.Title = ls_nome_janela

uo_ge501_comum luo
luo = create uo_ge501_comum

luo.of_limpa_log( ref ls_log )
luo.of_limpa_log_historico( ref ls_log )

Destroy(luo)

SQLCa.Exibe_Notificacao = False
gf_atualiza_data_execucao_tarefa(129,True)
end subroutine

public subroutine af_exec_vtex_receita ();string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_Janela = "Interface VTEX - Receita Manipula$$HEX2$$e700e300$$ENDHEX$$o"

If gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then 
	Halt Close
End If
	
dc_w_MDI.Title = ls_Janela

uo_ge501_integracao_vtex luo_interface
luo_interface = create uo_ge501_integracao_vtex
luo_interface.of_processa_integracao_vtex( 18 )
Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	gf_atualiza_data_execucao_tarefa(134,True)
End If	
end subroutine

public subroutine af_executa_interface_vtex_pedido_status (string ps_rede);string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_Janela = "Interface VTEX - Atualiza$$HEX2$$e700e300$$ENDHEX$$o Pedidos - STATUS (" + ps_rede + ")"

If 	gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then Halt Close
	
dc_w_MDI.Title = ls_Janela

uo_ge501_integracao_vtex luo_interface
luo_interface = create uo_ge501_integracao_vtex
luo_interface.of_processa_integracao_vtex(-2, ps_rede)
Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	
	Choose Case ps_rede
		Case 'DC'
			gf_atualiza_data_execucao_tarefa(109,True)
		Case 'PP'	
			gf_atualiza_data_execucao_tarefa(137,True)
		Case 'FA'
			gf_atualiza_data_execucao_tarefa(138,True)
	end Choose
	
End If	
end subroutine

public subroutine af_executa_interface_vtex_sld_rede_sm (string ps_parametros);long ll_pos1,ll_pos2
long ll_cd_filial

string ls_msg, ls_param, ls_nome_janela
string ls_id_rede

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_param = gf_replace(ps_parametros,'/VXSE/','',0)

ll_pos1 = pos(ls_param, '/',1)
ll_cd_filial = long( Mid( ls_param, 1, ll_pos1 - 1 ) )

ll_pos1++

ll_pos2 = pos(ls_param, '/', ll_pos1)
ls_id_rede = Mid( ls_param, ll_pos1, ll_pos2 - ll_pos1)

ll_pos2++
ls_nome_janela = Mid( ls_param, ll_pos2 ) 

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then Halt Close

dc_w_MDI.Title = ls_nome_janela

uo_ge501_integracao_vtex luo_interface

luo_interface = create uo_ge501_integracao_vtex

luo_interface.of_atualiza_saldo_rede( ll_cd_filial, ls_id_rede )

Destroy(luo_interface)
end subroutine

public subroutine af_exec_vtex_rastreio ();string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_Janela = "Interface VTEX - Rastreio"

If gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then 
	Halt Close
End If
	
dc_w_MDI.Title = ls_Janela

uo_ge501_integracao_vtex luo_interface
luo_interface = create uo_ge501_integracao_vtex
luo_interface.of_processa_integracao_vtex( 19 )
Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	gf_atualiza_data_execucao_tarefa(170,True)
End If	
end subroutine

public subroutine af_exec_consulta_remedio_produtos ();string ls_nome_janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_nome_janela = "INTERFACE CONSULTA REMEDIOS - PRODUTOS"

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then 
	Halt Close
End If

dc_w_MDI.Title = ls_nome_janela

uo_ge509_integracao_ecommerce luo_interface
luo_interface = create uo_ge509_integracao_ecommerce

//Executa interface de Produtos
luo_interface.of_processa_integracao( '5', 2)

Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	gf_atualiza_data_execucao_tarefa(201,True)
End If
end subroutine

public subroutine af_exec_consulta_remedio_pedidos ();string ls_nome_janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_nome_janela = "INTERFACE CONSULTA REMEDIOS - PEDIDOS"

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then 
	Halt Close
End If

dc_w_MDI.Title = ls_nome_janela

uo_ge509_integracao_ecommerce luo_interface
luo_interface = create uo_ge509_integracao_ecommerce

//Executa interface de Produtos
luo_interface.of_processa_integracao( '5', 0)

Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	gf_atualiza_data_execucao_tarefa(200,True)
End If
end subroutine

public subroutine af_exec_consulta_remedio_status ();string ls_nome_janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_nome_janela = "INTERFACE CONSULTA REMEDIOS - STATUS"

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then 
	Halt Close
End If

dc_w_MDI.Title = ls_nome_janela

uo_ge509_integracao_ecommerce luo_interface
luo_interface = create uo_ge509_integracao_ecommerce

//Executa interface de Produtos
luo_interface.of_processa_integracao( '5', 13)

Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	gf_atualiza_data_execucao_tarefa(202,True)
End If
end subroutine

public subroutine af_exec_vtex_pedido_status_rapido (string ps_rede);string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_Janela = "Interface VTEX - Atualiza$$HEX2$$e700e300$$ENDHEX$$o Pedidos - STATUS RAPIDO (" + ps_rede + ")"

If gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then Halt Close
	
dc_w_MDI.Title = ls_Janela

uo_ge501_integracao_vtex luo_interface
luo_interface = create uo_ge501_integracao_vtex
luo_interface.of_processa_integracao_vtex(22, ps_rede)

Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	
	Choose Case ps_rede
		Case 'DC'
			gf_atualiza_data_execucao_tarefa(223,True)
		Case 'PP'	
			gf_atualiza_data_execucao_tarefa(224,True)
		Case 'FA'
			gf_atualiza_data_execucao_tarefa(225,True)
	end Choose
	
End If	
end subroutine

public subroutine af_diretorio_analise_xml ();//O XML importado ser$$HEX1$$e100$$ENDHEX$$ movido p/ um diret$$HEX1$$f300$$ENDHEX$$rio
//especificado no .INI para que o sistema XX possa valid$$HEX1$$e100$$ENDHEX$$-lo
gvs_Dir_AnaliseXML = ProfileString(gvo_Aplicacao.ivs_Arquivo_INI, 'Diretorio', 'xmlanalise', "")

gvs_Dir_AnaliseXML_Erro = gvs_Dir_AnaliseXML + "ErroMover\"

If gvs_Dir_AnaliseXML <> "" Then
	If Not DirectoryExists( gvs_Dir_AnaliseXML ) Then CreateDirectory( gvs_Dir_AnaliseXML )
	
	//Diret$$HEX1$$f300$$ENDHEX$$rio auxiliar em casos de erro ao mover o XML
	If Not DirectoryExists( gvs_Dir_AnaliseXML_Erro ) Then CreateDirectory( gvs_Dir_AnaliseXML_Erro )
End If
end subroutine

public subroutine af_executa_interface_vtex_pedido (string ps_rede);string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_Janela = "Interface VTEX - Atualiza$$HEX2$$e700e300$$ENDHEX$$o Pedidos - " + ps_rede

If 	gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then 
	Halt Close
End If
	
dc_w_MDI.Title = ls_Janela

uo_ge501_integracao_vtex luo_interface
luo_interface = create uo_ge501_integracao_vtex
luo_interface.of_processa_integracao_vtex( -1, ps_rede )
Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	Choose case ps_rede
		Case 'FA'
			gf_atualiza_data_execucao_tarefa(95,True)
		CAse 'DC'
			gf_atualiza_data_execucao_tarefa(252,True)
		CAse 'PP'
			gf_atualiza_data_execucao_tarefa(253,True)
	End Choose
End If	
end subroutine

public subroutine af_executa_interface_vtex_sld_rede (string ps_tipo);string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

if ps_tipo = 'CD' Then
	ls_Janela = "Interface VTEX - Atualiza$$HEX2$$e700e300$$ENDHEX$$o Saldo Rede - CD"
Else
	ls_Janela = "Interface VTEX - Atualiza$$HEX2$$e700e300$$ENDHEX$$o Saldo Rede"
End if

If gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then Halt Close
dc_w_MDI.Title = ls_Janela

uo_ge501_integracao_vtex luo_interface
luo_interface = create uo_ge501_integracao_vtex

if ps_tipo = 'CD' Then
	luo_interface.of_processa_integracao_vtex( 23)
ELse
	luo_interface.of_processa_integracao_vtex( 10)
ENd if

Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False		
	if ps_tipo = 'CD' Then
		gf_atualiza_data_execucao_tarefa(254,True)	
	Else
		gf_atualiza_data_execucao_tarefa(96,True)	
	ENd if
End If

end subroutine

public subroutine af_exec_vtex_derma ();string ls_Janela

gvo_Aplicacao.of_Set_Alerta_Commit_Producao(false)

ls_Janela = "Interface VTEX - Dermaclub"

If gvo_Aplicacao.of_AppIsRunning(ls_Janela) Then 
	Halt Close
End If
	
dc_w_MDI.Title = ls_Janela

uo_ge501_vendas_dermaclub luo_interface
luo_interface = create uo_ge501_vendas_dermaclub
luo_interface.of_processa_interface( )
Destroy(luo_interface)

If af_verifica_conexao_base() Then
	SQLCa.Exibe_Notificacao = False
	gf_atualiza_data_execucao_tarefa(285,True)
End If	
end subroutine

public function string af_ajusta_tarefa_sap (string ps_parametros);string ls_param, ls_nome_janela
long ll_pos1, ll_cd_tabela, ll_pos2, ll_nr_controle

ls_param = gf_replace(ps_parametros,'/SAP/','',0)

ll_pos1 = pos(ls_param, '/',1)
ll_cd_tabela = long( Mid( ls_param, 1, ll_pos1 - 1 ) )

ll_pos1++

ll_pos2 = pos(ls_param, '/', ll_pos1)
ll_nr_controle = Long( Mid( ls_param, ll_pos1, ll_pos2 - ll_pos1) ) 

ll_pos2++
ls_nome_janela = Mid( ls_param, ll_pos2 ) 


return ls_nome_janela
end function

public function boolean af_exec_app_log (string as_id_execucao, boolean ab_exec_okay, ref string as_log);String ls_exec

if not ivb_monitoramento_ativo then return true

if ab_exec_okay then 
	ls_exec	= 'EXEC_OK'
else
	ls_exec	= 'EXEC_FAILURE'
end if

if lf_ge673_log_exec_tarefa(as_id_execucao, ls_exec, il_proxy_rest_kafka, REF as_log) then
	Return True
else
	Return False
End if
end function

public subroutine af_executa_interface_sap (string ps_id_execucao, string ps_parametros);Boolean	lb_retorno
long ll_pos1,ll_pos2, ll_nr_controle, ll_cd_tabela
string ls_msg, ls_param, ls_nome_janela


ls_param = gf_replace(ps_parametros,'/SAP/','',0)

ll_pos1 = pos(ls_param, '/',1)
ll_cd_tabela = long( Mid( ls_param, 1, ll_pos1 - 1 ) )

ll_pos1++

ll_pos2 = pos(ls_param, '/', ll_pos1)
ll_nr_controle = Long( Mid( ls_param, ll_pos1, ll_pos2 - ll_pos1) ) 

ll_pos2++
ls_nome_janela = Mid( ls_param, ll_pos2 ) 

If gvo_Aplicacao.of_AppIsRunning(ls_nome_janela) Then 
	af_exec_app_log(ps_id_execucao, False, REF ls_msg)
	Halt Close
End If

dc_w_MDI.Title = ls_nome_janela

uo_ge492_exportacao_sap luo_interface

luo_interface = create uo_ge492_exportacao_sap
lb_retorno = luo_interface.uf_executar( ll_cd_tabela, ll_nr_controle, ref ls_msg )

af_exec_app_log(ps_id_execucao, lb_retorno, REF ls_msg)

Destroy(luo_interface)
end subroutine

on es.create
appname="es"
message=create message
sqlca=create dc_uo_transacao
sqlda=create dynamicdescriptionarea
sqlsa=create dynamicstagingarea
error=create error
end on

on es.destroy
destroy(sqlca)
destroy(sqlda)
destroy(sqlsa)
destroy(error)
destroy(message)
end on

event open;Boolean lvb_Executando, lb_retorno, lb_log_inserido = False
Date	  ldh_data
Integer lvi_Tarefa, lvi_Hora
Long	ll_Id_Hist, ll_controle
String  lvs_Mensagem, lvs_Verifica_Versao, lvs_Diretorio, lvs_Tipo, lvs_Procedimento, &
		lvs_Auto, lvs_Opcao, lvs_msg_sap, lvs_id_execucao, lvs_erro, ls_retorno

uo_ge614_manifestacao_destinatario lo_man_dest

SetPointer(HourGlass!)
	
gvo_Aplicacao   = CREATE dc_uo_Aplicacao
gvo_Parametro   = CREATE uo_Parametro
io_Log_Hist	 = CREATE uo_ge530_log_hist_tarefa

is_Host_Name_Computer = gvo_aplicacao.is_ComputerName

gvo_Aplicacao.ivs_Arquivo_INI = "c:\sistemas\es\exe\exportacaos.ini"

lvs_Mensagem					= Upper(Trim(CommandParm()))
lvs_Verifica_Versao 			= ProfileString(gvo_Aplicacao.ivs_Arquivo_INI,"Desenvolvimento", "Verifica_Versao", "")
ivb_monitoramento_ativo	= ProfileString(gvo_aplicacao.ivs_arquivo_ini,"Agendamento", "Monitoramento_Ativo", "N") = "S"

If lvs_Verifica_Versao = "" or lvs_Verifica_Versao = "S" Then
	If lvs_Mensagem <> "VV" Then
		MessageBox("Aten$$HEX2$$e700e300$$ENDHEX$$o", "Este sistema n$$HEX1$$e300$$ENDHEX$$o poder$$HEX1$$e100$$ENDHEX$$ ser executado diretamente. ~r"+&
			"Favor informar o CPD.",StopSign!)
		Halt Close
	End If
End If

gvo_Aplicacao.ivo_Seguranca.Cd_Sistema	  = "ES"
gvo_Aplicacao.iapp_Aplicacao.DisplayName	= "Exporta$$HEX2$$e700e300$$ENDHEX$$oSupply"
gvo_Aplicacao.ivs_Arquivo_LOG			   = "c:\sistemas\es\arquivos\exportacaos.log"
gvo_Aplicacao.ivs_Versao					= "01.93"
gvo_Aplicacao.ivdt_Data_Versao			  = Date("21/07/2026")
gvs_Path_Exportacao = ProfileString(gvo_Aplicacao.ivs_Arquivo_INI,"Diretorio", "ExportacaoSupply", "")

//lvs_Mensagem = "/AUTO /SAP/98/0/ORDEM VENDA /idExec/20260505-1115189146-727-657"

If Pos(lvs_Mensagem,'/AUTO')>0 Then
	gvb_Auto = True
	gvo_Aplicacao.ivb_unica_execucao = False
	gvo_Aplicacao.ivo_Seguranca.ivb_LogIn = False
	gvo_Aplicacao.ivo_Seguranca.ivb_Controle_Acesso = False
	
	lvs_Mensagem = Trim(gf_replace(lvs_Mensagem,'/AUTO','',0))
	lvs_Mensagem = Mid(lvs_Mensagem,Pos(lvs_Mensagem,'/'))
	
	if Trim(Mid(lvs_Mensagem, 1, 5)) = '/SAP/' Then
		lvs_msg_sap = af_ajusta_tarefa_sap(lvs_mensagem)
		
		gvo_Aplicacao.Of_Set_Tarefa( lvs_msg_sap )
	Else
		gvo_Aplicacao.Of_Set_Tarefa( lvs_Mensagem )
	ENd if
	
	If Trim(Mid(lvs_Mensagem, 1, 5)) = '/C4EX'  Then
		lvs_Opcao = Trim(Mid(lvs_Mensagem, 7, 2))
		
		gvo_Aplicacao.Of_Set_Tarefa_EX( lvs_Mensagem, lvs_Opcao )
	End If
	
	if Pos(lvs_mensagem, '/idExec/') > 0 then
		lvs_id_execucao = Mid(lvs_Mensagem,Pos(lvs_Mensagem,'/idExec/') + 8)
	end if
Else
	gvo_Aplicacao.ivo_Seguranca.ivb_LogIn = True
	gvo_Aplicacao.ivo_Seguranca.ivb_Controle_Acesso = True
End If

gvo_Aplicacao.ivb_unica_execucao = False

If gvs_Path_Exportacao = '' Then
	MessageBox("Aten$$HEX2$$e700e300$$ENDHEX$$o", "Caminho destino dos arquivos de exporta$$HEX2$$e700e300$$ENDHEX$$o n$$HEX1$$e300$$ENDHEX$$o est$$HEX1$$e100$$ENDHEX$$ configurado no arquivo " + gvo_Aplicacao.ivs_Arquivo_INI , StopSign!)
	Halt Close			  
End If

gvo_Aplicacao.Event ue_Open(CommandLine)
gvo_Aplicacao.ivo_Seguranca.of_Get_IP()	  // For$$HEX1$$e700$$ENDHEX$$a obter HOST e IP
gvo_Parametro.of_Carrega_Parametros()
This.af_diretorio_analise_XML()

SetPointer(Arrow!)
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//Se for necess$$HEX1$$e100$$ENDHEX$$rio realmente, primeiro verifique se a conex$$HEX1$$e300$$ENDHEX$$o est$$HEX1$$e100$$ENDHEX$$ estabelecida (na tela/procedimento) 	//
//	caso n$$HEX1$$e300$$ENDHEX$$o esteja ent$$HEX1$$e300$$ENDHEX$$o conecte, pois se for colocada no open da aplica$$HEX2$$e700e300$$ENDHEX$$o todas as interfaces				//
//	ter$$HEX1$$e300$$ENDHEX$$o 2 conex$$HEX1$$f500$$ENDHEX$$es com o banco, sendo que n$$HEX1$$e300$$ENDHEX$$o utilizar$$HEX1$$e300$$ENDHEX$$o.															//	
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//SQLCA_CONSULTA	= create dc_uo_transacao																			//
//SQLCA_CONSULTA.ivs_database = "SYBASE"																				//
//SQLCA_CONSULTA.of_Connect(gvo_Aplicacao.ivs_DataSource, 'SQLCA - Consulta (AutoCommit)')			//
//SQLCA_CONSULTA.AutoCommit	= true																					//
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

If gvb_Auto Then
	try
		Choose Case Trim(Mid(lvs_Mensagem, 1, 5))
			Case '/AIS'
				lvs_Procedimento = "ES - Ajuste Invent$$HEX1$$e100$$ENDHEX$$rio SAP"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then 
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				
				uo_ge674_ajuste_inventario luo_ge674_ajuste_inventario
				
				Try
					luo_ge674_ajuste_inventario = Create uo_ge674_ajuste_inventario
					lb_retorno = luo_ge674_ajuste_inventario.of_executar() = 1
				Finally
					Destroy (luo_ge674_ajuste_inventario)
				End Try
				
			Case '/SGR'
				lvs_Procedimento = "ES - Processa Recupera$$HEX2$$e700e300$$ENDHEX$$o Saldo Segregado"
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then 
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				
				uo_ge647_recupera_segregado_rec luo_ge647_recupera_segregado_rec
				
				Try
					luo_ge647_recupera_segregado_rec = Create uo_ge647_recupera_segregado_rec
					lb_retorno = luo_ge647_recupera_segregado_rec.of_executa()
										
					gf_atualiza_data_execucao_tarefa(329, true)
				Finally
					Destroy (luo_ge647_recupera_segregado_rec)
				End Try
				
			Case '/PCR'
				lvs_Procedimento = "ES - Processa Log Exportacao Confirma Receb Transf"
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then 
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				
				uo_ge647_recupera_log_exp_crn luo_ge647_recupera_log_exp_crn
				
				Try
					luo_ge647_recupera_log_exp_crn = Create uo_ge647_recupera_log_exp_crn
					lb_retorno = luo_ge647_recupera_log_exp_crn.of_executa()
					
					gf_atualiza_data_execucao_tarefa(328, true)
				Finally
					Destroy (luo_ge647_recupera_log_exp_crn)
				End Try
				
			Case '/PCS'  // Processa_Chave_SAP
				lvs_Procedimento = "ES - Processa_Chave_SAP"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				
				uo_ge641_processa_atualizacao_chave_sap lo_Processa_Chave_SAP
				
				Try
					lo_Processa_Chave_SAP = Create uo_ge641_processa_atualizacao_chave_sap
					lb_retorno = lo_Processa_Chave_SAP.of_processa_atualizacao_chave()
					
					gf_atualiza_data_execucao_tarefa(300, true)
				Finally
					Destroy (lo_Processa_Chave_SAP)
				End Try
				
			Case '/SAP/'
				gvb_Carrega_Contas_Mult = False
				This.af_executa_interface_sap( lvs_id_execucao, lvs_Mensagem ) 
				lb_log_inserido = True
			Case '/DCNN' //DESCIDA DOS DOCNUM DO SAP 
				lvs_Procedimento = "ES - EXPORTACAO SAP DOCNUM - DESCIDA"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then 
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				gvb_Carrega_Contas_Mult = False
				dc_w_MDI.Title = lvs_Procedimento
				OpenWithParm(w_ge481_exportacao_sap, 'DOCNUM')
				
				ls_retorno = Message.StringParm
				
				lb_retorno = not ls_retorno = 'ERRO_IDENTIFICADO'
			Case '/PCV' //ES - ATUALIZACAO DE PONTOS CLUBE VENCIDOS
				lvs_Procedimento = "ES - ATUALIZACAO DE PONTOS CLUBE VENCIDOS"
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then 
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				gvb_Carrega_Contas_Mult = False
				dc_w_MDI.Title = lvs_Procedimento
				uo_fechamento_exportacao lo_Fechamento_Exportacao
				lo_Fechamento_Exportacao = CREATE uo_fechamento_exportacao
				
				lb_retorno = lo_Fechamento_Exportacao.of_fechamento_pontuacao_clube()
				
				if lb_retorno then
					lb_retorno = lo_Fechamento_Exportacao.of_Atualiza_Pontos_Vencidos()
				end if				
				
				Destroy(lo_Fechamento_Exportacao)
				gf_atualiza_data_execucao_tarefa(360, True)	 
				
			Case '/CARP' //COBRAN$$HEX1$$c700$$ENDHEX$$A AUTOMATICA RETORNOS PROJETO CONEXAO
				lvs_Procedimento = "ES -COBRANCA AUTO RET PROJETO CONEXAO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then 
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge141_retorno_conexao_pendente lo_Retornos_Conexao_Pendente
				lo_Retornos_Conexao_Pendente = CREATE uo_ge141_retorno_conexao_pendente
				
				lb_retorno = lo_Retornos_Conexao_Pendente.of_solicita_retorno()
								
				Destroy(lo_Retornos_Conexao_Pendente)
				gf_atualiza_data_execucao_tarefa(337, True)
				
			Case '/VGP' //ES - VISUALIZACAO DE GERACAO DE PEDIDOS
				lvs_Procedimento = "ES - VIS. DE GERACAO. PED."
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then 
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				gvb_Carrega_Contas_Mult = False
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge662_resumo_pedidos_pescador lo_Resumo_Pedido
				lo_Resumo_Pedido = CREATE uo_ge662_resumo_pedidos_pescador
				
				lb_retorno = lo_Resumo_Pedido.of_resumo_pedidos_pescador()
								
				Destroy(lo_Resumo_Pedido)
				gf_atualiza_data_execucao_tarefa(340, True)
				
			Case '/ESAP' //EXCE$$HEX2$$c700c300$$ENDHEX$$O SALDO AGENDAMENTO PRINCIPAL
				lvs_Procedimento = "ES -EXCECAO SALDO AGENDAMENTO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				gvb_Carrega_Contas_Mult = False
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge650_saldo_agendamento lo_Saldo_Agendamento
				
				lo_Saldo_Agendamento = CREATE uo_ge650_saldo_agendamento
				
				lb_retorno = lo_Saldo_Agendamento.of_atualiza_saldo_desconsiderado()
								
				Destroy(lo_Saldo_Agendamento)
				gf_atualiza_data_execucao_tarefa(330, True)
				
			Case '/EPSD' //EXCE$$HEX2$$c700c300$$ENDHEX$$O SALDO AGENDAMENTO 
				lvs_Procedimento = "ES -EXCECAO PROXIMO SALDO DESCONSIDERADO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				gvb_Carrega_Contas_Mult = False
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge650_saldo_agendamento lo_Proximo_Saldo_Desconsiderado
				lo_Proximo_Saldo_Desconsiderado = CREATE uo_ge650_saldo_agendamento
				
				lb_retorno = lo_Proximo_Saldo_Desconsiderado.of_envia_email_prox_saldo_desconsiderado()
							
				Destroy(lo_Proximo_Saldo_Desconsiderado)
				gf_atualiza_data_execucao_tarefa(332, True)
				
			Case '/ESA' //EXCE$$HEX2$$c700c300$$ENDHEX$$O SALDO AGENDAMENTO  
				lvs_Procedimento = "ES -EXCECAO SALDO AGENDADO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				gvb_Carrega_Contas_Mult = False
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge650_saldo_agendamento lo_Excecao_Saldo_Agendado
				lo_Excecao_Saldo_Agendado = CREATE uo_ge650_saldo_agendamento
				
				lb_retorno = lo_Excecao_Saldo_Agendado.of_envia_email_entrega_atrasada()
								
				Destroy(lo_Excecao_Saldo_Agendado)
				gf_atualiza_data_execucao_tarefa(333, True)
				
			Case '/PRD' 
				lvs_Procedimento = "ES - Exporta$$HEX2$$e700e300$$ENDHEX$$o Produto - SAP -> Sybase"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				// Para n$$HEX1$$e300$$ENDHEX$$o ficar gerando erro de conex$$HEX1$$e300$$ENDHEX$$o com a mult
				gvb_Carrega_Contas_Mult = False
				uo_ge473_produto_sap lo_Produto_SAP
				lo_Produto_SAP = Create uo_ge473_produto_sap
				
				lb_retorno = lo_Produto_SAP.of_Processa_Atualizacao()
								
				Destroy lo_Produto_SAP
				gf_atualiza_data_execucao_tarefa(63,True)		   
				
			Case '/EXPS' 
				lvs_Procedimento = "ES - EXPORTACAO SAP - SUBIDA"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				gvb_Carrega_Contas_Mult = False
				dc_w_MDI.Title = lvs_Procedimento
				OpenWithParm(w_ge481_exportacao_sap, 'EXPS')
				
				ls_retorno = Message.StringParm
				
				lb_retorno = not ls_retorno = 'ERRO_IDENTIFICADO'
				
				gf_atualiza_data_execucao_tarefa(77,True)   
				
			Case '/EXPD'
				lvs_Procedimento = "ES - EXPORTACAO SAP - DESCIDA"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				gvb_Carrega_Contas_Mult = False
				dc_w_MDI.Title = lvs_Procedimento
				OpenWithParm(w_ge481_exportacao_sap, 'EXPD')	
				
				ls_retorno = Message.StringParm
				
				lb_retorno = not ls_retorno = 'ERRO_IDENTIFICADO'
				
				gf_atualiza_data_execucao_tarefa(78,True)   
				
			Case '/GPAS'  //Gera$$HEX2$$e700e300$$ENDHEX$$o de pedidos de almoxarifado a partir de solicita$$HEX2$$e700f500$$ENDHEX$$es
				lvs_Procedimento = 'ES - GERA$$HEX2$$c700c300$$ENDHEX$$O DE PEDIDOS DE ALMOXARIFADO'
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		  
				
				uo_ge344_pedido_solicitacao luo_pedido
				
				Try
					luo_pedido = Create uo_ge344_pedido_solicitacao
					lb_retorno = luo_pedido.of_processa_solicitacoes ()
				Finally
					Destroy luo_pedido
				End Try
				
				gf_atualiza_data_execucao_tarefa (292, True)
				
			Case '/EPLA'  //Minimo Promo$$HEX2$$e700e300$$ENDHEX$$o Planograma
				lvs_Procedimento = 'ES - GERA$$HEX2$$c700c300$$ENDHEX$$O MIN PLANOGRAMA - SAP'
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		  
				
				uo_ge631_finaliza_min_planograma luo_min_planograma
				Try
					luo_min_planograma = Create uo_ge631_finaliza_min_planograma
					lb_retorno = luo_min_planograma.of_processa_envio ()	
				Finally
					Destroy luo_min_planograma
				End Try
				
				gf_atualiza_data_execucao_tarefa (293, True)				
				
			Case '/SPEP'  //Salva Periodo Eficiencia Pescador
				lvs_Procedimento = 'ES - SALVA PER$$HEX1$$cd00$$ENDHEX$$ODO EFICI$$HEX1$$ca00$$ENDHEX$$NCIA PESCADOR'
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		  
				
				uo_ge637_analise_eficiencia_pescador luo_aep
				Try
					luo_aep = Create uo_ge637_analise_eficiencia_pescador
					lb_retorno = luo_aep.of_handle_auto()
				Finally
					Destroy luo_aep
				End Try
				gf_atualiza_data_execucao_tarefa (297, True)		
				
			Case '/WMP'	 // RETORNO LISTA SEPARACAO PAD-PICKING
				
				lvi_Hora = Hour(Now())
				
				If lvi_Hora >= 18 and lvi_Hora < 20 Then Halt Close
				
				lvs_Procedimento =  "ES - RETORNO SEPARACAO-PADPICKING WMS"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		  
				
				uo_ge512_smart_picking   lo_PickRetorno
				lo_PickRetorno = Create uo_ge512_smart_picking
				
				lb_retorno = lo_PickRetorno.of_processar_retorno( )
				
				Destroy(lo_PickRetorno) 
				gf_atualiza_data_execucao_tarefa(120, True)	 
				
			Case '/GES'  // Exporta$$HEX2$$e700e300$$ENDHEX$$o Arquivos Gest$$HEX1$$e300$$ENDHEX$$o Estoque - DashBoard			  
				lvs_Procedimento =  "ES - Exporta$$HEX2$$e700e300$$ENDHEX$$o Gestao Estoque"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento 
				uo_ge519_extracao_gestao_estoque   lo_Extracao
				lo_Extracao = Create uo_ge519_extracao_gestao_estoque
				
				lb_retorno = lo_Extracao.of_processa_extracao( )
				
				Destroy(lo_Extracao)					 
				gf_atualiza_data_execucao_tarefa(128, True)
				
			Case '/AENF'  // ATUALIZACAO EMPURRADOS NAO FATURADOS			  
				lvs_Procedimento =  "ES - ATUALIZACAO EMPURRADOS NAO FATURADOS"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge644_empurrados_realocacao   lo_Atualizacao
				lo_Atualizacao = CREATE uo_ge644_empurrados_realocacao
				lb_retorno = lo_Atualizacao.of_principal()
				Destroy(lo_Atualizacao)
				//  gf_atualiza_data_execucao_tarefa(305, True)   //homologa 
				gf_atualiza_data_execucao_tarefa(303, True)   //Central			   
				
			Case '/DPD' // Atualiza$$HEX2$$e700e300$$ENDHEX$$o Desbloqueio Produtos Distribuidora
				lvs_Procedimento =  "ES - Debloqueio Produtos Distribuidora"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge162_desbloquear_produto  lo_Desbloqueio
				lo_Desbloqueio = Create uo_ge162_desbloquear_produto
				lb_retorno = lo_Desbloqueio.of_desbloqueia_produto_distribuidora()
				Destroy(lo_Desbloqueio)
				gf_atualiza_data_execucao_tarefa(154, True) 
				
			Case '/CPRD' //Carga de Produtos DermaClub
				lvs_Procedimento =  "ES - CARGA DE PRODUTOS DERMACLUB"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				
				uo_ge536_dermaclub_carga lo_Carga
				lo_Carga = Create uo_ge536_dermaclub_carga
				lb_retorno = lo_Carga.of_Processa_Carga_Produto()
				Destroy(lo_Carga)
				gf_atualiza_data_execucao_tarefa(160, True)
				
			Case '/EDEV' //Envio de Informa$$HEX2$$e700e300$$ENDHEX$$o DermaClub
				lvs_Procedimento =  "ES - ENVIO DE INFORMA$$HEX2$$c700c300$$ENDHEX$$O DERMACLUB"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge536_dermaclub_envio_info lo_Envio
				lo_Envio = Create uo_ge536_dermaclub_envio_info
				lb_retorno = lo_Envio.of_Processa_Envio()
				Destroy(lo_Envio)
				gf_atualiza_data_execucao_tarefa(164, True)
				
			Case '/DPH' // DISTRIBUI$$HEX2$$c700c300$$ENDHEX$$O PRODUTO HISTORICO
				lvs_Procedimento =  "ES - HISTORICO DISTRIBUIDORA PRODUTO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge546_distribuidora_historico_nova luo_dist_hist
				Try
					luo_dist_hist = create uo_ge546_distribuidora_historico_nova
					lb_retorno = luo_dist_hist.of_processa_historico( )
					gf_atualiza_data_execucao_tarefa( 161 ,true)
				Finally
					Destroy (luo_dist_hist)
				End Try   
				
			Case '/SCT1' // CARGA SCANNTECH
				lvs_Procedimento =  "SCANNTECH DIARIA-BLOCO1"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge538_scanntech_lote lo_scann1
				Try
					lo_scann1 = create uo_ge538_scanntech_lote
					lb_retorno = lo_scann1.of_processar_bloco_lote(1)
					gf_atualiza_data_execucao_tarefa(162 ,true)
				Finally
					Destroy (lo_scann1)
				End Try	 
				
			Case '/SCT2' // CARGA SCANNTECH
				lvs_Procedimento =  "SCANNTECH DIARIA-BLOCO2"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge538_scanntech_lote lo_scann2
				Try
					lo_scann2 = create uo_ge538_scanntech_lote
					lb_retorno = lo_scann2.of_processar_bloco_lote(2)
					gf_atualiza_data_execucao_tarefa( 166 ,true)
				Finally
					Destroy (lo_scann2)
				End Try	 
				
			Case '/SCT3' // CARGA SCANNTECH
				lvs_Procedimento =  "SCANNTECH DIARIA-BLOCO3"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge538_scanntech_lote lo_scann3
				Try
					lo_scann3 = create uo_ge538_scanntech_lote
					lb_retorno = lo_scann3.of_processar_bloco_lote(3)
					gf_atualiza_data_execucao_tarefa(167 ,true)
				Finally
					Destroy (lo_scann3)
				End Try	 
				
			Case '/SCF' // CARGA SCANNTECH FECHAMENTO  ///
				lvs_Procedimento =  "ES - CARGA SCANTECH FECHAMENTO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge538_scanntech_lote lo_scannfecha
				Try
					lo_scannfecha = create uo_ge538_scanntech_lote
					lb_retorno = lo_scannfecha.of_processar_scanntech_fechamento( )
					gf_atualiza_data_execucao_tarefa( 163 ,true)
				Finally
					Destroy (lo_scannfecha)
				End Try	
				
			Case '/WMT' // ATUALIZA FINALIZA$$HEX2$$c700c300$$ENDHEX$$O SEPARACAO
				lvs_Procedimento =  "ES - FINALIZA SEPARACAO WMS"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge547_fatura_automatico lo_separacao
				Try
					lo_separacao = create uo_ge547_fatura_automatico
					lb_retorno = lo_separacao.of_finaliza_separacao()
					gf_atualiza_data_execucao_tarefa( 165 ,true)
				Finally
					Destroy (lo_separacao)
				End Try	 
				
			Case '/WMC' // EXCLUSAO ENDERECO CONTROLADO CD WMS
				lvs_Procedimento =  "ES - EXCLUSAO ENDERECO CONTROLADO WMS"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge571_enderecos_wms lo_exclusao
				Try
					lo_exclusao = create uo_ge571_enderecos_wms
					
					// Entre as 17:00 at$$HEX1$$e900$$ENDHEX$$ as 06:00 podem estar ocorrendo abastecimento,
					// por seguran$$HEX1$$e700$$ENDHEX$$a este hor$$HEX1$$e100$$ENDHEX$$rio o sistema n$$HEX1$$e300$$ENDHEX$$o ir$$HEX1$$e100$$ENDHEX$$ executar automaticamente o processo de exclus$$HEX1$$e300$$ENDHEX$$o de endere$$HEX1$$e700$$ENDHEX$$o
					// Esta ocorrendo alguns casos onde o sistema inclu$$HEX1$$ed00$$ENDHEX$$ um pro no endere$$HEX1$$e700$$ENDHEX$$o e depois exclui
					If Hour(Now()) >= 6 and Hour(Now()) <= 17 Then
						lb_retorno = lo_exclusao.of_processa_exclusao_endereco(0)
					else
						lb_retorno = False
					End If
					
					gf_atualiza_data_execucao_tarefa( 186 ,true)
				Finally
					Destroy (lo_exclusao)
				End Try			
				
			Case '/SCT4' // EMAIL DIARIO SCANNTECH
				lvs_Procedimento =  "ES - ENVIO EMAIL SCANTECH DIARIO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge538_scanntech_lote lo_scann_email
				Try
					lo_scann_email = create uo_ge538_scanntech_lote
					lb_retorno = lo_scann_email.of_envia_email_diario()
					gf_atualiza_data_execucao_tarefa( 187 ,true)
				Finally
					Destroy (lo_scann_email)
				End Try	
				
			Case '/VECP' //Verifica$$HEX2$$e700e300$$ENDHEX$$o de Endere$$HEX1$$e700$$ENDHEX$$o Controlado no Pad Picking
				lvs_Procedimento = "ES - VERIFIC END CONTRO PAD PICKING WMS"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				
				uo_ge512_smart_picking lo_Endereco
				lo_Endereco = Create uo_ge512_smart_picking
				lb_retorno = lo_Endereco.of_processa_lista_endereco_controlado()
				Destroy(lo_Endereco)
				
				gf_atualiza_data_execucao_tarefa(188, True)
				
			Case '/GNE' // EMAIL AUTOMATICO AO CONCLUIR FATURAMENTO - GNRE
				lvs_Procedimento =  "ES - ENVIO EMAIL GNRE"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge582_aviso_pagmto_guia lo_aviso_pagmto
				Try
					lo_aviso_pagmto = create uo_ge582_aviso_pagmto_guia
					lb_retorno = lo_aviso_pagmto.of_processa_aviso()
					gf_atualiza_data_execucao_tarefa( 199 ,true)
				Finally
					Destroy (lo_aviso_pagmto)
				End Try	
				
			Case '/SEB' // EMAIL AUTOMATICO PARA SOLICITA$$HEX2$$c700d500$$ENDHEX$$ES EB REJEITADAS GE 586
				lvs_Procedimento =  "ES - SOLICITACAO EB LOJAS EMAIL"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge586_envio_email_automatico lo_envio_email_eb
				Try
					lo_envio_email_eb = create uo_ge586_envio_email_automatico
					lb_retorno = lo_envio_email_eb.of_verifica_processa()
					gf_atualiza_data_execucao_tarefa( 213 ,true)
				Finally
					Destroy (lo_envio_email_eb)
				End Try
				
			Case '/CPD' //Carga tabela - Integracao PBM Portal Drogaria (Interplayer )
				lvs_Procedimento =  "ES - CARGA DE PRODUTOS PBM - PORTAL DROGARIA (INTERPLAYER)"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge556_interplayers_carga_tabela lo
				lo = Create uo_ge556_interplayers_carga_tabela
				lb_retorno = lo.of_processa_lista_produto()
				If IsValid( lo ) Then Destroy( lo )			  
				gf_atualiza_data_execucao_tarefa(214, True)
				
			Case '/WME' 
				lvs_Procedimento =  "ES - EXCLUSAO CONF COLETOR WMS"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge603_dados_conferencia lo_exclusao_confe
				Try
					lo_exclusao_confe = create uo_ge603_dados_conferencia
					lb_retorno = lo_exclusao_confe.of_processa_exclusao_conferencia()
					gf_atualiza_data_execucao_tarefa(216 ,true)
				Finally
					Destroy (lo_exclusao_confe)
				End Try	
				
			Case '/PNF'
				lvs_Procedimento = "ES - PEDIDO FILIAL DISTRIB NAO FATURADO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				
				Try
					uo_es107_pedidos_aprovacao_atrasada lo_pedido_nao_faturado
					lo_pedido_nao_faturado = Create uo_es107_pedidos_aprovacao_atrasada
					lb_retorno = lo_pedido_nao_faturado.of_processa_pedidos_pendentes ()
				Finally
					Destroy (lo_pedido_nao_faturado)
				End try
				gf_atualiza_data_execucao_tarefa (217, True)
				
			Case '/AGD' 
				lvs_Procedimento = 'ES - Envio NFs Agendamento de Entrega'
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge330_agendamento_entrega lo_Agendamento
				Try
					lo_Agendamento = Create uo_ge330_agendamento_entrega
					lb_retorno = lo_Agendamento.of_processa_envio_arquivo_agendamento()
				Finally
					Destroy(lo_Agendamento) 
				End Try
				gf_atualiza_data_execucao_tarefa (226, True)
				
			Case '/CPU' 
				lvs_Procedimento = 'ES - CANCELA PEDIDO URGENTE'
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento				
				uo_ge609_cancela_pedido_urgente lo_Cancela	 
				Try
					lo_Cancela = Create uo_ge609_cancela_pedido_urgente
					lb_retorno = lo_Cancela.of_Cancela_Pedido_Urgente_Pendente( )
				Finally
					Destroy(lo_Cancela)
				End Try	 
				gf_atualiza_data_execucao_tarefa (227, True)	
				
			Case '/IMPQ' //Importa$$HEX2$$e700e300$$ENDHEX$$o de NF quimidrol
				lvs_Procedimento = "ES - IMPORTANDO NF QUIMIDROL  - AUTO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				uo_ge614_importacoes lo_imp_nf_qui
				
				Try
					lo_imp_nf_qui = Create uo_ge614_importacoes
					lb_retorno = lo_imp_nf_qui.of_importacao_nf_quimidrol( )
				Finally
					Destroy (lo_imp_nf_qui)
				End Try
				
				gf_atualiza_data_execucao_tarefa(301, true)
				
			Case '/IMPX' //Importa$$HEX2$$e700e300$$ENDHEX$$o de XML enviado por e-mail
				lvs_Procedimento = "ES - IMPORTANDO XML  - AUTO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				uo_ge614_importacoes lo_imp
				
				Try
					lo_imp = Create uo_ge614_importacoes
					lb_retorno = lo_imp.of_importacao_xml( )
				Finally
					Destroy (lo_imp)
				End Try
				gf_atualiza_data_execucao_tarefa(230, true)
				
			Case '/IPNF' //Importa$$HEX2$$e700e300$$ENDHEX$$o de NF 
				lvs_Procedimento = "ES - IMPORTANDO NF FILIAIS  - AUTO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				uo_ge614_importacoes lo_imp_nf
				Try
					lo_imp_nf = Create uo_ge614_importacoes
					lb_retorno = lo_imp_nf.of_importacao_nf_filiais( )
				Finally
					Destroy lo_imp_nf	 
				End Try
				gf_atualiza_data_execucao_tarefa(231, true)
				
			Case '/IPN2' //Importa$$HEX2$$e700e300$$ENDHEX$$o de NF 
				lvs_Procedimento = "ES - IMPORTANDO NF CENTRAL  - AUTO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				uo_ge614_importacoes lo_imp_nf_cd
				Try
					lo_imp_nf_cd = Create uo_ge614_importacoes
					lb_retorno = lo_imp_nf_cd.of_importacao_nf_cd( )
				Finally
					Destroy lo_imp_nf_cd	
				End Try
				gf_atualiza_data_execucao_tarefa(244, true)
				
			Case '/IPDD' //Localizando Documentos Destinados
				lvs_Procedimento = "ES - LOCALIZANDO DOCUMENTOS DESTINADOS - AUTO"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				uo_ge614_eventos_sefaz lo_Destinados
				Try
					lo_Destinados = Create uo_ge614_eventos_sefaz
					lb_retorno = lo_Destinados.of_localiza_documentos_destinados( )
				Finally
					Destroy lo_Destinados	 
				End Try
				gf_atualiza_data_execucao_tarefa(233, true)
				
			Case '/VNCA' //Verifica NF canceladas
				lvs_Procedimento = "Verificando Notas Fiscais Canceladas - Auto"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				uo_ge614_importacoes lo_nf_canc
				Try
					lo_nf_canc = Create uo_ge614_importacoes
					lb_retorno = lo_nf_canc.of_verifica_notas_canceladas( )
				Finally
					Destroy lo_nf_canc	 
				End Try
				
				gf_atualiza_data_execucao_tarefa(235, true)
			Case '/MADE' //Processando Manifesta$$HEX2$$e700e300$$ENDHEX$$o do Destinat$$HEX1$$e100$$ENDHEX$$rio
				lvs_Procedimento = "Processando Manifesta$$HEX2$$e700e300$$ENDHEX$$o do Destinat$$HEX1$$e100$$ENDHEX$$rio (Fiscal) - Auto"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				
				Try
					lo_man_dest = Create uo_ge614_manifestacao_destinatario
					lb_retorno = lo_man_dest.of_processa_manifestacao_destinatario('DESTINADAS')
				Finally
					Destroy lo_man_dest	 
				End Try
				
				gf_atualiza_data_execucao_tarefa(236, true)
			Case '/MADC' //Processando Manifesta$$HEX2$$e700e300$$ENDHEX$$o do Destinat$$HEX1$$e100$$ENDHEX$$rio (Compras)
				lvs_Procedimento = "Processando Manifesta$$HEX2$$e700e300$$ENDHEX$$o do Destinat$$HEX1$$e100$$ENDHEX$$rio (Compras) - Auto"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				
				Try
					lo_man_dest = Create uo_ge614_manifestacao_destinatario
					lb_retorno = lo_man_dest.of_processa_manifestacao_destinatario('COMPRA')
				Finally
					Destroy lo_man_dest	 
				End Try
				
				gf_atualiza_data_execucao_tarefa(236, true)
				
			Case '/MADP' //Processando Manifesta$$HEX2$$e700e300$$ENDHEX$$o do Destinat$$HEX1$$e100$$ENDHEX$$rio (Compras Pendentes)
				lvs_Procedimento = "Processando Manifesta$$HEX2$$e700e300$$ENDHEX$$o do Destinat$$HEX1$$e100$$ENDHEX$$rio (Compras Pendentes) - Auto"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				
				Try
					lo_man_dest = Create uo_ge614_manifestacao_destinatario
					lb_retorno = lo_man_dest.of_processa_manifestacao_destinatario('COMPRA_PENDENTE')
				Finally
					Destroy lo_man_dest	 
				End Try
				
				gf_atualiza_data_execucao_tarefa(236, true)
				
			Case '/EECS' //Envia e-mail das coletas pendente de notas do segregado
				lvs_Procedimento = "ES - ENVIA EMAIL COLETA PEND. NOTA SEGR"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				uo_ge614_envia_email_coleta_pendente lo_env_em
				Try
					lo_env_em = Create uo_ge614_envia_email_coleta_pendente
					lb_retorno = lo_env_em.of_envia_email_coleta_pendente( )
				Finally
					Destroy lo_env_em	 
				End Try
				
				gf_atualiza_data_execucao_tarefa(238, true)
				
			Case '/PXCM' //Processa os XMLs de notas manuais de compra pendente
				lvs_Procedimento = "Processa XML de Notas de Compra Manual Pendente - Auto"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				uo_ge551_processa_nf_compra_manual_pendente lo_proc_nf
				Try
					lo_proc_nf = Create uo_ge551_processa_nf_compra_manual_pendente
					lb_retorno = lo_proc_nf.of_processa_nf_compra_manual_pendente( )
				Finally
					Destroy lo_proc_nf	 
				End Try
				gf_atualiza_data_execucao_tarefa(239, true)
				
			Case '/WPUR' //Processa envia email para filial sobre: Nota de Transfer$$HEX1$$ea00$$ENDHEX$$ncia - Faturamento Urgente 
				lvs_Procedimento = "ES - AVISO NOTA TRANSF - FAT.URGEN WMS"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				uo_ge615_aviso_email lo_aviso
				Try
					lo_aviso = Create uo_ge615_aviso_email
					lb_retorno = lo_aviso.of_processa_envio_informacao( )
				Finally
					Destroy lo_aviso	 
				End Try
				gf_atualiza_data_execucao_tarefa(240, true)		 
				
			Case '/WMNF' //Processa Execu$$HEX2$$e700e300$$ENDHEX$$o Movimento Tributa$$HEX2$$e700e300$$ENDHEX$$o SAIDA ( CD - > Filial  ) 
				lvs_Procedimento = "ES - MOVIMENTO TRIB SAIDA WMS"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				uo_ge616_grava_movimento_trib_saida lo_mov
				Try
					lo_mov = Create uo_ge616_grava_movimento_trib_saida
					lb_retorno = lo_mov.of_processa_atualizacao( )
				Finally
					Destroy lo_mov	 
				End Try
				gf_atualiza_data_execucao_tarefa(241, true)		 
				
			Case '/SLP' //Exporta o saldo dos produtos ( Legado -> SAP )
				lvs_Procedimento = 'ES - EXPORTACAO SAP SALDO PRODUTOS - Subida'
				
				If gvo_Aplicacao.of_AppIsRunning (lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				If gvo_aplicacao.ivs_datasource = 'homologa' then
					// Para n$$HEX1$$e300$$ENDHEX$$o ficar gerando erro de conex$$HEX1$$e300$$ENDHEX$$o com a mult
					gvb_Carrega_Contas_Mult = False
				End if
				
				dc_w_MDI.Title = lvs_Procedimento
				OpenWithParm (w_ge481_exportacao_sap, 'SLP')
				
				ls_retorno = Message.StringParm
				
				lb_retorno = not ls_retorno = 'ERRO_IDENTIFICADO'
				
			Case '/WMRN'  //Processa Cria$$HEX2$$e700e300$$ENDHEX$$o dos Romaneios
				lvs_Procedimento = "ES - CRIAR ROMANEIO WMS"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				
				uo_ge622_wms_romaneio lo_roma
				
				Try
					lo_roma = Create uo_ge622_wms_romaneio
					lb_retorno = lo_roma.of_processa_cria_romaneio( )
				Finally
					Destroy lo_roma	 
				End Try
				
				gf_atualiza_data_execucao_tarefa(250, True)
				
			Case '/DINT'
				lvs_Procedimento = "ES - HISTORICO DISTRIB DADOS INTEGRA"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				lb_retorno = gf_pg_dados_int (lvs_Mensagem)
				
			Case '/EDIN'
				lvs_Procedimento = "EX - DADOS INTEGRA - EXCLUS$$HEX1$$c300$$ENDHEX$$O"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				lb_retorno = gf_pg_dados_int_exclusao (lvs_Mensagem)
				
			Case '/PVSV'  //Baixa de produtos vencidos sem vendas
				lvs_Procedimento = "ES - ZERAR EB PRDUTOS VENCIDOS PRESTES" 
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				
				uo_ge621_baixa_venc_semvenda lo_baixa
				Try
					lo_baixa = Create uo_ge621_baixa_venc_semvenda
					lb_retorno = lo_baixa.of_executa_processo ()
				Finally
					Destroy lo_baixa
				End Try
				
				gf_atualiza_data_execucao_tarefa (251, True)			
				
			Case '/PAPR'  //Aprova Retirada de Estoque (Compras) Autom$$HEX1$$e100$$ENDHEX$$tica
				lvs_Procedimento = "ES - APROVACAO AUTOM RETIRADA ESTOQUE"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				
				uo_ge624_retirada_estoque lo_atualiza
				Try
					lo_atualiza = Create uo_ge624_retirada_estoque
					lb_retorno = lo_atualiza.of_processa_aprovacoes ()
				Finally
					Destroy lo_atualiza
				End Try
				
				gf_atualiza_data_execucao_tarefa (282, True)		
				
			Case '/DDIV'  //Envio de arquivos de diverg$$HEX1$$ea00$$ENDHEX$$ncias para as distribuidoras
				lvs_Procedimento = "ES - DIVERG$$HEX1$$ca00$$ENDHEX$$NCIA DISTRIBUIDORA"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				
				uo_es108_distribuidora_divergencia luo_dist
				
				Try
					luo_dist = Create uo_es108_distribuidora_divergencia
					lb_retorno = luo_dist.of_executa_processo ()
				Finally
					Destroy luo_dist
				End Try
				
				gf_atualiza_data_execucao_tarefa (284, True)			
				
			Case '/GER'
				lvs_Procedimento = "ES - GERANDO ANALISE GERAL" 
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento	 
				Open(w_ge137_planilha_analise_geral)
				
				ls_retorno = Message.StringParm
				
				lb_retorno = Not ls_retorno = 'SUCESSO'
				
				gf_atualiza_data_execucao_tarefa(62, True)
				
				gvo_Aplicacao.Event ue_Exit()
				Halt Close					   
				
			Case '/CPED'  //Cancela Pedidos Sem Lista de Separacao: Picking Alternado
				lvs_Procedimento = "ES - CANCELA PEDIDOS SEM PICKING (Alternado)"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		   
				
				uo_ge640_cancela_ped_sem_picking luo_canc
				Try
					luo_canc = Create uo_ge640_cancela_ped_sem_picking
					lb_retorno = luo_canc.of_processa_cancelamento()
				Finally
					Destroy luo_canc
				End Try
				gf_atualiza_data_execucao_tarefa (300, True)
				
			Case '/LI01' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 1"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal1 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 1
				USING SQLCA;
				
				execute sp_limpa_base_dados_mensal1;
				
				lb_retorno = True
			Case '/LI02' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 2"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal2 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 2
				USING SQLCA;
				execute sp_limpa_base_dados_mensal2;
				
				lb_retorno = True
			Case '/LI03' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 3"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal3 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 3
				USING SQLCA;
				execute sp_limpa_base_dados_mensal3;
				
				lb_retorno = True
			Case '/LI04' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 4"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal4 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 4
				USING SQLCA;
				execute sp_limpa_base_dados_mensal4;
				
				lb_retorno = True
			Case '/LI05' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 5"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal5 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 5
				USING SQLCA;
				execute sp_limpa_base_dados_mensal5;
				
				lb_retorno = True
			Case '/LI06' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 6"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal6 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 6
				USING SQLCA;
				execute sp_limpa_base_dados_mensal6;
				
				lb_retorno = True
			Case '/LI07' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 7"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal7 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 7
				USING SQLCA;
				execute sp_limpa_base_dados_mensal7;
				
				lb_retorno = True
			Case '/LI08' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 8"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal8 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 8
				USING SQLCA;
				execute sp_limpa_base_dados_mensal8;
				
				lb_retorno = True
			Case '/LI09' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 9"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal9 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 9
				USING SQLCA;
				execute sp_limpa_base_dados_mensal9;
				
				lb_retorno = True
			Case '/LI10' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 10"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal10 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 10
				USING SQLCA;
				execute sp_limpa_base_dados_mensal10;
				
				lb_retorno = True
			Case '/LI11' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 11"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal11 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 11
				USING SQLCA;
				execute sp_limpa_base_dados_mensal11;
				
				lb_retorno = True
			Case '/LI12' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 12"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal12 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 12
				USING SQLCA;
				execute sp_limpa_base_dados_mensal12;
				
				lb_retorno = True
			Case '/LI13' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 13"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal13 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 13
				USING SQLCA;
				execute sp_limpa_base_dados_mensal13;
				
				lb_retorno = True
			Case '/LI14' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 14"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal14 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 14
				USING SQLCA;
				execute sp_limpa_base_dados_mensal14;
				
				lb_retorno = True
			Case '/LI15' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 15"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal15 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 15
				USING SQLCA;
				execute sp_limpa_base_dados_mensal15;
				
				lb_retorno = True
			Case '/LI16' //Limpeza dos dados das tabelas selecionadas
				lvs_Procedimento = "ES - Limpeza de Dados 16"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_base_dados_mensal16 PROCEDURE FOR
					dbo.sp_limpa_base_dados_mensal 16
				USING SQLCA;
				execute sp_limpa_base_dados_mensal16;
				
				lb_retorno = True
			Case '/LIMP' //Limpeza do banco de dados  
				lvs_Procedimento = "ES - Limpeza Tabela Termino"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				DECLARE sp_limpa_tabela_horario PROCEDURE FOR
					dbo.sp_limpa_tabela_horario
				USING SQLCA;
				execute sp_limpa_tabela_horario;
				
				lb_retorno = True
			Case '/FACD' //Encerra os abastecimentos pendentes do CD
				lvs_Procedimento = "ES - ENCERRA ABASTECIMENDO PENDENTE CD"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento)  Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		  
				If gf_finaliza_abastecimento_pend_cd() Then
					lb_retorno = gf_atualiza_data_execucao_tarefa(335, true)
				End If
				
			Case '/CRAP'  //Horario Corte Recebimento Arquivo Preco Distribuidora
				lvs_Procedimento = "ES - HR CORTE RECEB ARQUIVO PRECO DISTRIBUIDORA"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento		  
				
				uo_ge655_aviso_email_receb_precos luo_preco_email
				Try
					luo_preco_email = Create uo_ge655_aviso_email_receb_precos
					lb_retorno = luo_preco_email.of_processa_envio_preco_fornecedor()
				Finally
					Destroy luo_preco_email
				End Try
				
			Case '/EFUC' //Envia email de faturamento urgente para contatos respons$$HEX1$$e100$$ENDHEX$$veis por tipo de pedido de distribuidora
				lvs_Procedimento = 'ES - EMAIL FAT.URG. PARA CONTATOS'
				
				If gvo_Aplicacao.of_AppIsRunning (lvs_Procedimento) then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge615_aviso_email lo_aviso_contatos
				Try
					lo_aviso_contatos = Create uo_ge615_aviso_email
					lb_retorno = lo_aviso_contatos.of_processa_envio_contatos ()
				Finally
					Destroy lo_aviso_contatos
				End Try
				gf_atualiza_data_execucao_tarefa (336, True)
				
			Case '/EPPC' //Processa o cancelamento dos produtos dos pedidos empurrados
				lvs_Procedimento = 'ES - CANCELA PRODUTOS DOS PEDIDOS EMPURRADOS'
				
				If gvo_Aplicacao.of_AppIsRunning (lvs_Procedimento) then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge659_cancela_ped_empurrado lo_cancela_ped_empurrado
				
				Try
					lo_cancela_ped_empurrado = Create uo_ge659_cancela_ped_empurrado
					lb_retorno = lo_cancela_ped_empurrado.of_processar_cancelamento_ped_empurrado ()
				Finally
					Destroy lo_cancela_ped_empurrado
				End Try
				
			Case '/ABPE' //Processa a atualiza$$HEX2$$e700e300$$ENDHEX$$o Bloqueio/Desbloqueio do produto no endere$$HEX1$$e700$$ENDHEX$$o
				lvs_Procedimento = 'ES - ATUALIZA STATUS BLOQUEIO/DESBLOQUEIO DO PRODUTO NO ENDERE$$HEX1$$c700$$ENDHEX$$O'
				
				If gvo_Aplicacao.of_AppIsRunning (lvs_Procedimento) then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				dc_w_MDI.Title = lvs_Procedimento
				uo_ge666_atualiza_bloqueio_produto_end lo_atualiza_bloqueio_produto_end
				
				Try
					lo_atualiza_bloqueio_produto_end = Create uo_ge666_atualiza_bloqueio_produto_end
					lb_retorno = lo_atualiza_bloqueio_produto_end.of_processa_bloqueio_produto_end ()
				Finally
					Destroy lo_atualiza_bloqueio_produto_end
				End Try
				
			Case '/RNFL' 
				lvs_Procedimento = "ES - CONFIRMAR MOVIMENTA$$HEX2$$c700c300$$ENDHEX$$O DOS PRODUTOS TRANSF. FILIAIS -> CD"
				
				If gvo_Aplicacao.of_AppIsRunning(lvs_Procedimento) Then
					af_exec_app_log(lvs_id_execucao, False, REF lvs_erro)
					Halt Close
				End If
				
				gvb_Carrega_Contas_Mult = False
				dc_w_MDI.Title = lvs_Procedimento
				OpenWithParm(w_ge481_exportacao_sap, 'RNFL')
				
				ls_retorno = Message.StringParm
				
				lb_retorno = not ls_retorno = 'ERRO_IDENTIFICADO'
			Case Else
				MessageBox("Aten$$HEX2$$e700e300$$ENDHEX$$o", "Par$$HEX1$$e200$$ENDHEX$$metro para execu$$HEX2$$e700e300$$ENDHEX$$o autom$$HEX1$$e100$$ENDHEX$$tica ["+lvs_Mensagem+"] inv$$HEX1$$e100$$ENDHEX$$lido.", StopSign!)
		End Choose
		
		if not IsNull(lvs_id_execucao) and Trim(lvs_id_execucao) <> '' and Not lb_log_inserido then
			af_exec_app_log(lvs_id_execucao, lb_retorno, REF lvs_erro)
		end if
	finally
		Try
			gvo_Aplicacao.Event ue_Exit() 
			This.Event Close()
		Finally
			Halt Close
		End Try
	end try
End If
end event

