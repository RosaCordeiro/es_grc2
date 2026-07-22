HA$PBExportHeader$uo_es107_pedidos_aprovacao_atrasada.sru
forward
global type uo_es107_pedidos_aprovacao_atrasada from nonvisualobject
end type
end forward

global type uo_es107_pedidos_aprovacao_atrasada from nonvisualobject
end type
global uo_es107_pedidos_aprovacao_atrasada uo_es107_pedidos_aprovacao_atrasada

type variables
Boolean			ib_Sucesso
Date				idt_Movimento
dc_uo_ds_base	ids_ped_nao_faturados
String			is_parametro_data_ultimo_envio = 'DT_ULTIMO_EMAIL_PEDIDO_NAO_FATURADO'
end variables

forward prototypes
public subroutine of_obtem_pedidos_pendentes ()
public subroutine of_gera_email_pedidos_pendentes ()
public subroutine of_obtem_data_execucao ()
public subroutine of_atualiza_data_execucao ()
public function boolean of_envia_email_pedidos_pendentes (string as_texto_email, string as_email_loja)
public function boolean of_processa_pedidos_pendentes ()
end prototypes

public subroutine of_obtem_pedidos_pendentes ();ib_Sucesso = False

If not ids_ped_nao_faturados.of_ChangeDataObject ('ds_es107_pedido_nao_faturado', False) then
	gvo_aplicacao.of_grava_log ('Pedidos pendentes de faturamento: Erro ao alterar a DS [ds_es107_pedido_nao_faturado] - uo_es107_pedidos_aprovacao_atrasada.of_obtem_pedidos_pendentes')
	Return
End if

If ids_ped_nao_faturados.Retrieve (RelativeDate (idt_Movimento, -6)) < 0 then
	gvo_aplicacao.of_grava_log ('Pedidos pendentes de faturamento: Erro na leitura da DS [ds_es107_pedido_nao_faturado] - uo_es107_pedidos_aprovacao_atrasada.of_obtem_pedidos_pendentes - SQLCA.SQLErrText = ' + SQLCA.SQLErrText)
	Return
End if

ib_Sucesso = True

Return
end subroutine

public subroutine of_gera_email_pedidos_pendentes ();//Declara$$HEX2$$e700f500$$ENDHEX$$es
Long		ll_Linha, &
			ll_cd_filial, &
			ll_cd_filial_ant
String	ls_Texto_email, &
			ls_Texto_inicial, &
			ls_Email_Loja, &
			ls_cabecalho_tabela

//Procedimento

ib_Sucesso       = False
ll_cd_filial_ant = 0
ls_Texto_inicial = '<!DOCTYPE html><html><head> ' + &
							'<style> ' + &
								'table { ' + &
									'border:0px none #ffffff; ' + &
									'border-collapse:collapse; ' + &
									'border-spacing:3px; ' + &
									'padding:5px; ' + &
								'} ' + &
								'table th { ' + &
									'border:0px none #ffffff; ' + &
									'padding:5px; ' + &
									'background: #f0f0f0; ' + &
									'color: #313030; ' + &
								'} ' + &
								'table td { ' + &
									'border:0px none #ffffff; ' + &
									'text-align:left; ' + &
									'padding:5px; ' + &
									'background: #ffffff; ' + &
									'color: #313030; ' + &
								'} ' + &
							'</style> ' + &
						'</head> ' + &
						'<body> ' + &
							'<table> ' + &
								'<thead> ' + &
									'<tr> ' + &
										'<th>Pedidos Urgentes da Filial para Distribuidoras Ainda N$$HEX1$$e300$$ENDHEX$$o Faturados</th> ' + &
									'</tr> ' + &
								'</thead> ' + &
						'<tbody> ' + &
						'<tr> '

ls_cabecalho_tabela = '<head> ' + &
								'<style> ' + &
									'table { ' + &
										'border:0px none; ' + &
										'border-collapse:collapse; ' + &
										'padding:5px; ' + &
									'} ' + &
									'table th { ' + &
										'border:0px none; ' + &
										'padding:5px; ' + &
										'background: #f0f0f0; ' + &
										'color: #313030; ' + &
									'} ' + &
									'table td { ' + &
										'border:0px none; ' + &
										'text-align:left; ' + &
										'padding:5px; ' + &
										'background: #ffffff; ' + &
										'color: #313030; ' + &
									'} ' + &
								'</style> ' + &
							'</head> ' + &
							'<body> ' + &
								'<table> ' + &
									'<thead> ' + &
										'<tr> ' + &
											'<th>Pedido</th> ' + &
											'<th>Situa$$HEX2$$e700e300$$ENDHEX$$o</th> ' + &
											'<th>Respons$$HEX1$$e100$$ENDHEX$$vel na Loja</th> ' + &
											'<th>Produto</th> ' + &
											'<th>Qtd. Pedida</th> ' + &
										'</tr> ' + &
									'</thead> ' + &
							'<tbody> '

For ll_Linha = 1 to ids_ped_nao_faturados.RowCount ()
	
	ll_cd_filial = ids_ped_nao_faturados.Object.cd_filial [ll_Linha]
	
	If ll_cd_filial <> ll_cd_filial_ant then
		If ll_cd_filial_ant <> 0 then
			If not of_envia_email_pedidos_pendentes (ls_Texto_Email, ls_Email_Loja) then
				Return
			End if
		End if
		
		ll_cd_filial_ant = ll_cd_filial
		ls_Texto_Email   = ls_Texto_inicial + '<td><b>&nbsp;Loja: ' + String (ll_cd_filial) + '-' + ids_ped_nao_faturados.Object.nm_fantasia [ll_Linha] + ' </b></td> ' + ls_cabecalho_tabela
		
		If gvo_Aplicacao.ivs_DataSource = 'central' then
			ls_Email_Loja = String (ll_cd_filial, '0000') + '@clamedlocal.com.br'
		End If
	End if
	
	ls_Texto_Email = ls_Texto_Email + '<tr>' + &
												 '<td>&nbsp;' + String (ids_ped_nao_faturados.Object.nr_pedido_empurrado [ll_Linha]) +  '</td>' + &
												 '<td>&nbsp;' + ids_ped_nao_faturados.Object.id_situacao_pedido [ll_Linha] + '</td>' + &
												 '<td>&nbsp;' + String (ids_ped_nao_faturados.Object.nr_matricula_inclusao [ll_Linha]) + &
														  ' - ' + ids_ped_nao_faturados.Object.nm_usuario_pedido [ll_Linha] + '</td>' + &
												 '<td>&nbsp;' + String (ids_ped_nao_faturados.Object.cd_produto [ll_Linha]) + &
														  ' - ' + ids_ped_nao_faturados.Object.de_produto [ll_Linha] + &
														  ' : ' + ids_ped_nao_faturados.Object.de_apresentacao_estoque [ll_Linha] + '</td>' + &
												 '<td>&nbsp;' + String (ids_ped_nao_faturados.Object.qt_empurrada [ll_Linha]) + '</td>' + &
												 '</tr>'
Next

If ll_Linha > 0 then
	If not of_envia_email_pedidos_pendentes (ls_Texto_Email, ls_Email_Loja) then
		Return
	End if
End if

ib_Sucesso = True

Return
end subroutine

public subroutine of_obtem_data_execucao ();//Declara$$HEX2$$e700f500$$ENDHEX$$es
Date		ldt_ultimo_envio
String	ls_parametro, &
			ls_Log

//Procedimento

ib_Sucesso    = False
idt_Movimento = Date (gf_GetServerDate())

SELECT vl_parametro
  INTO :ls_parametro
  FROM parametro_geral
 WHERE cd_parametro = :is_parametro_data_ultimo_envio
 USING SQLCA;

If SQLCA.SQLCode = -1 then
	ls_Log = "Erro ao ler o par$$HEX1$$e200$$ENDHEX$$metro '" + is_parametro_data_ultimo_envio + "': uo_el107_pedidos_aprovacao_atrasada.of_obtem_data_execucao (). Erro: " + SQLCA.SQLErrText
	gvo_aplicacao.of_grava_log (ls_Log)
	Return
else
	ldt_ultimo_envio = Date (ls_parametro)
	
	If ldt_ultimo_envio >= idt_Movimento then
		ls_Log = 'Rotina j$$HEX1$$e100$$ENDHEX$$ executada para a data de movimento: uo_el107_pedidos_aprovacao_atrasada.of_obtem_data_execucao ().'
		gvo_aplicacao.of_grava_log (ls_Log)
		Return
	else
		ib_Sucesso = True
	End if
End If

Return
end subroutine

public subroutine of_atualiza_data_execucao ();// Declara$$HEX2$$e700f500$$ENDHEX$$es
String	ls_dta_atualiza, &
			ls_Log

// Procedimento
ls_dta_atualiza = String (idt_Movimento, 'dd/mm/yyyy')

UPDATE parametro_geral
	SET vl_parametro = :ls_dta_atualiza
 WHERE cd_parametro = :is_parametro_data_ultimo_envio
 USING SQLCA;

If SQLCA.SQLCode = -1 then
	ls_Log = "Erro na atualizacao do par$$HEX1$$e200$$ENDHEX$$metro '" + is_parametro_data_ultimo_envio + "' Erro: " + SQLCA.SQLErrText
	gvo_aplicacao.of_grava_log (ls_Log)
	ib_Sucesso = False
Else
	SQLCA.of_Commit ()
End If 

Return
end subroutine

public function boolean of_envia_email_pedidos_pendentes (string as_texto_email, string as_email_loja);//Declara$$HEX2$$e700f500$$ENDHEX$$es
Long		ll_Cod_Msg
s_email	str_email	//ge202

//Procedimento

ib_Sucesso = False
ll_Cod_Msg = 303

as_texto_email = as_texto_email + '</tr></tbody></table>' + &
														'<head> ' + &
															'<style> ' + &
																'table { ' + &
																'} ' + &
																'table th { ' + &
																'} ' + &
																'table td { ' + &
																	'color: #1f497d; height: "2"' + &
																'} ' + &
															'</style> ' + &
														'</head> ' + &
													'</body></html>'

str_email.ps_Mensagem	= as_texto_email
str_email.ps_to[1] 		= as_email_loja
str_email.pb_Assinatura	= True

If gf_ge202_envia_email_padrao (ll_Cod_Msg, str_email) then
	ib_Sucesso = True
End if

Return ib_Sucesso
end function

public function boolean of_processa_pedidos_pendentes ();of_obtem_data_execucao ()

If not ib_sucesso then
	Return False
End if

of_obtem_pedidos_pendentes ()

If not ib_sucesso then
	Return False
End if

If ids_ped_nao_faturados.RowCount () = 0 then
	Return True
End if

of_gera_email_pedidos_pendentes ()

If not ib_sucesso then
	Return False
End if

of_atualiza_data_execucao ()

If not ib_sucesso then
	Return False
End if

Return True
end function

on uo_es107_pedidos_aprovacao_atrasada.create
call super::create
TriggerEvent( this, "constructor" )
end on

on uo_es107_pedidos_aprovacao_atrasada.destroy
TriggerEvent( this, "destructor" )
call super::destroy
end on

event constructor;ids_ped_nao_faturados = Create dc_uo_ds_base
end event

event destructor;If IsValid (ids_ped_nao_faturados) then
	Destroy (ids_ped_nao_faturados)
End if
end event

