HA$PBExportHeader$uo_es108_distribuidora_divergencia.sru
forward
global type uo_es108_distribuidora_divergencia from nonvisualobject
end type
end forward

global type uo_es108_distribuidora_divergencia from nonvisualobject
end type
global uo_es108_distribuidora_divergencia uo_es108_distribuidora_divergencia

type variables
Boolean			ib_ponderado

Date				idt_inicio, &
					idt_termino

dc_uo_ds_base	ids_lista_distrib, &
					ids_divprz_notas, &
					ids_divprz_notas_sel, &
					ids_divprz_prod_nota_div, &
					ids_divnor_notas, &
					ids_divnor_notas_sel, &
					ids_divcnx_notas, &
					ids_divcnx_notas_sel
					
dc_uo_zip		iuo_zip

Decimal			ipc_juros
Decimal {2}		idc_limite_inferior

Integer			ii_Ano_Ref, &
					ii_Mes_Ref, &
					ii_qtd_distr

String			is_Arquivo_Conexao, &
					is_Arquivo_Normal, &
					is_Arquivo_Prazo, &
					is_limite_inferior
String			is_Endereco_Arquivos		//= 'G:\DivergenciasDistribuidora\' (est$$HEX1$$e100$$ENDHEX$$ no .ini)
end variables

forward prototypes
public function boolean of_executa_processo ()
public function boolean of_processa_distribuidoras (string as_tipo_execucao, long al_qtd_distrib)
public function boolean of_processa_div_prazo (string as_distribuidora)
public function boolean of_processa_div_normal (string as_distribuidora)
public function boolean of_processa_div_conexao (string as_distribuidora)
public function boolean of_carrega_parametros ()
public subroutine of_obtem_datas ()
public function boolean of_divprz_calcula_prazo_ponderado (long al_filial, string as_fornecedor, long al_nota, string as_especie, string as_serie, ref long al_dias_ponderado)
public function boolean of_divprz_filial_distribuidora (long al_filial, string as_distribuidora, ref string as_filial_distribuidora)
public function boolean of_divprz_calcula_valor_divergencia_nota (long al_filial, string as_fornecedor, long al_nota, string as_especie, string as_serie, long al_dias_titulo, ref decimal adc_valor_fora_prazo, ref decimal adc_divergencia)
public function boolean of_divprz_processa_notas (string as_distribuidora, ref dc_uo_ds_base ads_notas_sel)
public function boolean of_salva_planilha (string as_tipo_planilha, string as_distribuidora, dc_uo_ds_base ads_planilha, ref string as_nome_arquivo)
public function boolean of_divnor_processa_notas (string as_distribuidora, ref dc_uo_ds_base ads_notas_sel)
public function boolean of_divcnx_processa_notas (string as_distribuidora, ref dc_uo_ds_base ads_notas_sel)
public subroutine of_divprz_verifica_distrib_ponderado (string as_distribuidora)
public function boolean of_busca_destinatarios (string as_distribuidora, ref string as_para[], ref string as_copia[])
public subroutine of_mensagem_processo (string as_erro_msg)
public function boolean of_cria_ds ()
public function boolean of_divprz_verifica_divergencia (long al_filial, string as_fornecedor, long al_nota, string as_especie, string as_serie, long al_dias_pgto, ref long al_dias_nota, ref long al_count)
public function boolean of_compacta_arquivos (string as_distribuidora, string as_nm_arquivo_zip, string as_nm_arquivo_div)
public function boolean of_envia_planilhas (string as_distribuidora, string as_nm_fantasia)
end prototypes

public function boolean of_executa_processo ();Date		ldt_Hoje
Integer	li_Ano_Atual, &
			li_Mes_Atual
Long		ll_qtd_dist_proc, &
			ll_linhas
String	ls_tipo_exec

of_obtem_datas ()

If not of_carrega_parametros () then
	Return False
End if

ids_lista_distrib = Create dc_uo_ds_base
iuo_zip           = Create dc_uo_zip

Try
	iuo_Zip.of_Salva_Estrutura (False)
	
	If not ids_lista_distrib.of_ChangeDataObject ('ds_es108_lista_distrib_mensal', False) then
		of_mensagem_processo ('Erro ao alterar a DS [ds_es108_lista_distrib_mensal] - uo_es108_distribuidora_divergencia.of_executa_processo')
		Return False
	End if
	
	ll_linhas = ids_lista_distrib.Retrieve (ii_Ano_Ref, ii_Mes_Ref, ii_qtd_distr)
	
	//Verifica se h$$HEX1$$e100$$ENDHEX$$ dados para a rotina mensal
	Choose case ll_linhas
		case is < 0
			of_mensagem_processo ('Erro na leitura da lista de distribuidoras (rotina mensal)')
			Return False
		case is > 0
			ls_tipo_exec = 'M'
		case 0
			//N$$HEX1$$e300$$ENDHEX$$o havendo dados para a rotina mensal, verifica se h$$HEX1$$e100$$ENDHEX$$ demanda pra processar alguma distribuidora
			If not ids_lista_distrib.of_ChangeDataObject ('ds_es108_lista_distrib_eventual', False) then
				of_mensagem_processo ('Erro ao alterar a DS [ds_es108_lista_distrib_eventual] - uo_es108_distribuidora_divergencia.of_executa_processo')
				Return False
			End if
			
			ll_linhas = ids_lista_distrib.Retrieve (ii_Ano_Ref, ii_Mes_Ref, ii_qtd_distr)
			
			Choose case ll_linhas
				case is < 0
					of_mensagem_processo ('Erro na leitura da lista de distribuidoras (rotina eventual)')
					Return False
				case is > 0
					ls_tipo_exec = 'E'
				case 0
					//Tamb$$HEX1$$e900$$ENDHEX$$m n$$HEX1$$e300$$ENDHEX$$o h$$HEX1$$e100$$ENDHEX$$ distribuidora para execu$$HEX2$$e700e300$$ENDHEX$$o sob demanda
					Return True
			End choose
	End choose
	
	If not of_processa_distribuidoras (ls_tipo_exec, ll_linhas) then
		Return False
	End if
	
Finally
	Destroy ids_lista_distrib
	Destroy iuo_zip
End try

Return True
end function

public function boolean of_processa_distribuidoras (string as_tipo_execucao, long al_qtd_distrib);Boolean	lb_Sucesso
Long		ll_linha
String	ls_Distribuidora, &
			ls_Nm_Fantasia

Open (w_aguarde_3)

Try
	w_aguarde_3.uo_progress.of_SetMax (al_qtd_distrib)
	
	If not of_cria_ds () then
		Return True
	End if
	
	For ll_linha = 1 to al_qtd_distrib
		lb_Sucesso       = False
		ls_Distribuidora = ids_lista_distrib.Object.cd_distribuidora [ll_linha]
		ls_Nm_Fantasia   = ids_lista_distrib.Object.nm_fantasia      [ll_linha]
		w_aguarde_3.uo_progress.of_SetProgress (ll_linha)
		w_aguarde_3.wf_SetText ('Processando ' + String (ll_linha) + ' de ' + String (al_qtd_distrib), 1)
		w_aguarde_3.wf_SetText ('Distribuidora ' + ls_Distribuidora, 2)
		
		//Marca o in$$HEX1$$ed00$$ENDHEX$$cio do processamento da distribuidora
		If as_tipo_execucao = 'M' then
			INSERT INTO distribuidora_envio_diverg
							(
							  nr_ano_referencia
							, nr_mes_referencia
							, cd_distribuidora
							, dh_inicio_processamento
							, dh_termino_processamento
							)
					VALUES (
							  :ii_ano_ref
							, :ii_mes_ref
							, :ls_Distribuidora
							, GETDATE ()
							, NULL
							)
			 USING SQLCA;
		else
			UPDATE distribuidora_envio_diverg
				SET dh_inicio_processamento = GETDATE ()
			 WHERE nr_ano_referencia = :ii_ano_ref
				AND nr_mes_referencia = :ii_mes_ref
				AND cd_distribuidora  = :ls_Distribuidora
			USING SQLCA;
		End if
		
		If SQLCA.SQLCode <> 0 then
			of_mensagem_processo ('Erro ao marcar o in$$HEX1$$ed00$$ENDHEX$$cio do processamento da distribuidora ' + ls_Distribuidora + ': ' + SQLCA.SQLErrText)
			Return False
		End if
		
		SQLCA.of_Commit ()
		
		If not of_processa_div_prazo (ls_Distribuidora) then
			Return false
		End if

		If not of_processa_div_normal (ls_Distribuidora) then
			Return false
		End if
		
		If not of_processa_div_conexao (ls_Distribuidora) then
			Return false
		End if

		//Envia e-mail com as planilhas para a distribuidora
		If not of_envia_planilhas (ls_Distribuidora, ls_Nm_Fantasia) then
			Return false
		End if
		
		//Marca o t$$HEX1$$e900$$ENDHEX$$rmino do processamento da distribuidora
		UPDATE distribuidora_envio_diverg
			SET dh_termino_processamento = GETDATE ()
		 WHERE nr_ano_referencia = :ii_ano_ref
			AND nr_mes_referencia = :ii_mes_ref
			AND cd_distribuidora  = :ls_Distribuidora
		USING SQLCA;
		
		If SQLCA.SQLCode <> 0 then
			of_mensagem_processo ('Erro ao marcar o t$$HEX1$$e900$$ENDHEX$$rmino do processamento da distribuidora ' + ls_Distribuidora + ': ' + SQLCA.SQLErrText)
			Return False
		End if
		
		SQLCA.of_Commit ()
		lb_Sucesso = True
	Next
	
Finally
	If not lb_Sucesso then
		SQLCA.of_RollBack ()
	End if
	
	If IsValid (ids_divprz_notas)         then Destroy ids_divprz_notas
	If IsValid (ids_divprz_notas_sel)     then Destroy ids_divprz_notas_sel
	If IsValid (ids_divprz_prod_nota_div) then Destroy ids_divprz_prod_nota_div
	If IsValid (ids_divnor_notas)         then Destroy ids_divnor_notas
	If IsValid (ids_divnor_notas_sel)     then Destroy ids_divnor_notas_sel
	If IsValid (ids_divcnx_notas)         then Destroy ids_divcnx_notas
	If IsValid (ids_divcnx_notas_sel)     then Destroy ids_divcnx_notas_sel
	
	Close (w_aguarde_3)
End try

Return True
end function

public function boolean of_processa_div_prazo (string as_distribuidora);w_aguarde_3.wf_SetText ('Diverg$$HEX1$$ea00$$ENDHEX$$ncias de prazo', 3)

If not of_divprz_processa_notas (as_distribuidora, Ref ids_divprz_notas_sel) then
	Return False
End if

If not of_salva_planilha ('PRAZO', as_distribuidora, ids_divprz_notas_sel, Ref is_Arquivo_Prazo) then
	Return False
End if

ids_divprz_notas_sel.Reset ()
w_aguarde_3.uo_progress_2.of_reset ()

Return True
end function

public function boolean of_processa_div_normal (string as_distribuidora);w_aguarde_3.wf_SetText ('Diverg$$HEX1$$ea00$$ENDHEX$$ncias normais', 3)

If not of_divnor_processa_notas (as_distribuidora, Ref ids_divnor_notas_sel) then
	Return False
End if

If not of_salva_planilha ('NORMAL', as_distribuidora, ids_divnor_notas_sel, Ref is_Arquivo_Normal) then
	Return False
End if

ids_divnor_notas_sel.Reset ()
w_aguarde_3.uo_progress_2.of_reset ()

Return True
end function

public function boolean of_processa_div_conexao (string as_distribuidora);w_aguarde_3.wf_SetText ('Diverg$$HEX1$$ea00$$ENDHEX$$ncias de conex$$HEX1$$e300$$ENDHEX$$o', 3)

If not of_divcnx_processa_notas (as_distribuidora, Ref ids_divcnx_notas_sel) then
	Return False
End if

If not of_salva_planilha ('CONEXAO', as_distribuidora, ids_divcnx_notas_sel, Ref is_Arquivo_Conexao) then
	Return False
End if

ids_divcnx_notas_sel.Reset ()
w_aguarde_3.uo_progress_2.of_reset ()

Return True
end function

public function boolean of_carrega_parametros ();String	ls_parametro

//ENDERE$$HEX1$$c700$$ENDHEX$$O PARA SALVAR OS ARQUIVOS DE DIVERG$$HEX1$$ca00$$ENDHEX$$NCIA
is_Endereco_Arquivos = ProfileString (gvo_aplicacao.ivs_arquivo_ini, 'Diretorio', 'Exportacao_Divergencias', '')

If Trim (is_Endereco_Arquivos) = '' then
	of_mensagem_processo ("O endere$$HEX1$$e700$$ENDHEX$$o para salvamento das planilhas de diverg$$HEX1$$ea00$$ENDHEX$$ncia n$$HEX1$$e300$$ENDHEX$$o foi encontrado no arquivo .ini ('" + gvo_aplicacao.ivs_arquivo_ini + "', Chaves: [Diretorio], [Exportacao_Divergencias])")
	Return False
End if

//LIMITE INFERIOR DO VALOR DA DIVERG$$HEX1$$ca00$$ENDHEX$$NCIA A SER CONSIDERADO

ls_parametro = 'ID_DIFERENCA_DIVERGENCIA_FORN'

SELECT CAST (vl_parametro AS DECIMAL (5,2))
  INTO :idc_limite_inferior
  FROM wms_parametro
 WHERE cd_parametro = :ls_parametro
 USING SQLCA;

Choose case SQLCA.SQLCode
	case is < 0
		of_mensagem_processo ('Erro na leitura do par$$HEX1$$e200$$ENDHEX$$metro ' + ls_parametro + ': ' + SQLCA.SQLErrText)
		Return False
	case 100
		of_mensagem_processo ('O par$$HEX1$$e200$$ENDHEX$$metro ' + ls_parametro + ' n$$HEX1$$e300$$ENDHEX$$o est$$HEX1$$e100$$ENDHEX$$ cadastrado')
		Return False
End choose

is_limite_inferior = gf_Valor_Com_Ponto (idc_limite_inferior)

//QTD MAXIMA DISTRIBUIDORAS POR EXECUCAO DA GERACAO DE PLANILHAS DE DIVERGENCIA

ls_parametro = 'QT_DISTRIBUIDORA_GERACAO_DIVERGENCIA'

SELECT CAST (vl_parametro AS INTEGER)
  INTO :ii_qtd_distr
  FROM wms_parametro
 WHERE cd_parametro = :ls_parametro
 USING SQLCA;

Choose case SQLCA.SQLCode
	case is < 0
		of_mensagem_processo ('Erro na leitura do par$$HEX1$$e200$$ENDHEX$$metro ' + ls_parametro + ': ' + SQLCA.SQLErrText)
		Return False
	case 100
		of_mensagem_processo ('O par$$HEX1$$e200$$ENDHEX$$metro ' + ls_parametro + ' n$$HEX1$$e300$$ENDHEX$$o est$$HEX1$$e100$$ENDHEX$$ cadastrado')
		Return False
End choose

//PERCENTUAL DE JUROS DI$$HEX1$$c100$$ENDHEX$$RIOS
Select pc_juros_diario
Into :ipc_juros
From parametro
Where id_parametro = '1'
Using SqlCa;

Choose Case SqlCa.SqlCode 
	Case 0
		If IsNull(ipc_juros) Then ipc_juros = 0
	Case 100
		of_mensagem_processo ('Par$$HEX1$$e200$$ENDHEX$$metro PC_JUROS_DIARIO n$$HEX1$$e300$$ENDHEX$$o localizado')
		Return False
	Case -1
		of_mensagem_processo ('Erro na leitura do par$$HEX1$$e200$$ENDHEX$$metro PC_JUROS_DIARIO: ' + SQLCA.SQLErrText)
		Return False
End Choose

Return True
end function

public subroutine of_obtem_datas ();Date		ldt_Hoje

Integer	li_Ano_Atual, &
			li_Mes_Atual

ldt_Hoje     = Date  (gf_GetServerDate ())
li_Ano_Atual = Year  (ldt_Hoje)
li_Mes_Atual = Month (ldt_Hoje)
			
If li_Mes_Atual = 1 then
	ii_Ano_Ref = li_Ano_Atual - 1
	ii_Mes_Ref = 12
else
	ii_Ano_Ref = li_Ano_Atual
	ii_Mes_Ref = li_Mes_Atual - 1
End if

idt_inicio  = Date (ii_Ano_Ref, ii_Mes_Ref, 1)
idt_termino = RelativeDate (Date (li_Ano_Atual, li_Mes_Atual, 1), -1)

Return
end subroutine

public function boolean of_divprz_calcula_prazo_ponderado (long al_filial, string as_fornecedor, long al_nota, string as_especie, string as_serie, ref long al_dias_ponderado);Decimal lvdc_Nota,&
		lvdc_Valor_Prazo

Select sum(Round(((Round(i.vl_preco_unitario * ((100 - i.pc_desconto) / 100), 2) - i.vl_icms_repassado)  + i.vl_icms_st) * i.qt_faturada, 2) + isnull(i.vl_outras_despesas,0)),
	   sum((Round(((Round(i.vl_preco_unitario * ((100 - i.pc_desconto) / 100), 2) - i.vl_icms_repassado)  + i.vl_icms_st) * i.qt_faturada, 2) + isnull(i.vl_outras_despesas,0)) * nr_dias_pagamento)
Into :lvdc_Nota, :lvdc_Valor_Prazo	   
From nf_compra n, item_nf_compra i, pedido_distribuidora_produto p
Where n.cd_filial               = :al_filial
  and n.cd_fornecedor           = :as_fornecedor
  and n.nr_nf                   = :al_nota
  and n.de_especie              = :as_especie
  and n.de_serie                = :as_serie
  and n.cd_filial               = i.cd_filial
  and n.cd_fornecedor           = i.cd_fornecedor
  and n.nr_nf                   = i.nr_nf
  and n.de_especie              = i.de_especie
  and n.de_serie                = i.de_serie
  and p.cd_filial               = n.cd_filial
  and p.nr_pedido_distribuidora = n.nr_pedido_distribuidora
  and p.cd_produto              = i.cd_produto
  Using SqlCa;
    
  Choose Case SqlCa.SqlCode 
	Case 0
		
		al_Dias_Ponderado = Round(lvdc_Valor_Prazo / lvdc_Nota, 0)
		
		Return True
	Case 100
		of_mensagem_processo ('Nota fiscal ' + String (al_nota) + '/' + as_especie + '/' + as_serie + ' da filial ' + String (al_filial) + ', fornecedor ' + as_fornecedor + ', n$$HEX1$$e300$$ENDHEX$$o localizada')

	Case -1
		of_mensagem_processo ('Erro na leitura do prazo ponderado da Nota fiscal ' + &
						 					String (al_nota) + '/' + as_especie + '/' + as_serie + ' da filial ' + String (al_filial) + ', fornecedor ' + as_fornecedor + '. Erro: ' + SQLCA.SQLErrText)

End Choose
  
Return False
end function

public function boolean of_divprz_filial_distribuidora (long al_filial, string as_distribuidora, ref string as_filial_distribuidora);Select cd_filial_distribuidora
Into :as_Filial_distribuidora
From filial_distribuidora
Where cd_filial 	     = :al_Filial
  and cd_distribuidora = :as_Distribuidora
Using SqlCa;

Choose Case SqlCa.SqlCode
	Case 0
		Return True
	Case 100
		of_mensagem_processo ('C$$HEX1$$f300$$ENDHEX$$digo da filial ' + String (al_Filial) + ' na distribuidora ' + as_distribuidora + ' n$$HEX1$$e300$$ENDHEX$$o foi localizado')
	Case -1
		of_mensagem_processo ('Erro na localiza$$HEX2$$e700e300$$ENDHEX$$o do c$$HEX1$$f300$$ENDHEX$$digo da filial na distribuidora: ' + SQLCA.SQLErrText)
End Choose

Return False
end function

public function boolean of_divprz_calcula_valor_divergencia_nota (long al_filial, string as_fornecedor, long al_nota, string as_especie, string as_serie, long al_dias_titulo, ref decimal adc_valor_fora_prazo, ref decimal adc_divergencia);Decimal lvdc_Valor,&
		lvdc_Juros_Diario

Long lvl_Linha,&
	 lvl_Produto,&
	 lvl_Dias_Diferenca,&
	 lvl_Dias_Produto, &
	 lvl_Tot_Lin
	 
adc_Valor_Fora_Prazo = 0
adc_Divergencia		= 0

ids_divprz_prod_nota_div.Reset ()
ids_divprz_prod_nota_div.of_RestoreSQLOriginal ()

If not ib_ponderado Then
	ids_divprz_prod_nota_div.of_AppendWhere("pp.nr_dias_pagamento > " + String(al_Dias_Titulo))
Else
	ids_divprz_prod_nota_div.of_AppendWhere("pp.nr_dias_pagamento = " + String(al_Dias_Titulo))
End If

lvl_Tot_Lin = ids_divprz_prod_nota_div.Retrieve(al_Filial, as_Fornecedor, al_Nota, as_Especie, as_Serie, al_Dias_Titulo)

For lvl_Linha = 1 To lvl_Tot_Lin
	
	lvl_Produto 	   = ids_divprz_prod_nota_div.Object.cd_produto		  [lvl_Linha]
	lvl_Dias_Produto  = ids_divprz_prod_nota_div.Object.nr_dias_pagamento [lvl_Linha]
	lvdc_Juros_Diario = ids_divprz_prod_nota_div.Object.pc_juros_diario	  [lvl_Linha]
	
	Select Sum(round(i.qt_faturada * (round(i.vl_preco_unitario * ((100 - i.pc_desconto) / 100), 2) - isnull(i.vl_icms_repassado,0)), 2) + Round(i.qt_faturada * isnull(i.vl_icms_st,0), 2) + isnull(i.vl_outras_despesas,0))
	Into :lvdc_Valor
	From nf_compra n, item_nf_compra i, pedido_distribuidora_produto pp
	Where i.cd_filial                 = n.cd_filial
	  	and i.cd_fornecedor            = n.cd_fornecedor
	  	and i.nr_nf                    = n.nr_nf
	 	and i.de_especie               = n.de_especie
	  	and i.de_serie                 = n.de_serie
	  	and pp.cd_filial               = n.cd_filial
	  	and pp.nr_pedido_distribuidora = n.nr_pedido_distribuidora
	  	and pp.cd_produto              = i.cd_produto
	  	and n.cd_filial                = :al_Filial
	  	and n.cd_fornecedor            = :as_Fornecedor
	  	and n.nr_nf                    = :al_Nota
	  	and n.de_especie               = :as_Especie
	  	and n.de_serie                 = :as_Serie
	  	and i.cd_produto               = :lvl_Produto
	Using SqlCa;
		
	If SqlCa.SqlCode = -1 Then
		of_mensagem_processo ('Erro na apura$$HEX2$$e700e300$$ENDHEX$$o do valor do produto fora do prazo: ' + SQLCA.SQLErrText)
		Return False
		Exit
	End If
	
	adc_Valor_Fora_Prazo   	= adc_Valor_Fora_Prazo + lvdc_Valor
	lvl_Dias_Diferenca 		= lvl_Dias_Produto - al_Dias_Titulo
	adc_Divergencia    		= adc_Divergencia + Round(lvdc_Valor * ((lvl_Dias_Diferenca * lvdc_Juros_Diario) / 100), 2)
Next

Return True
end function

public function boolean of_divprz_processa_notas (string as_distribuidora, ref dc_uo_ds_base ads_notas_sel);//Declara$$HEX2$$e700f500$$ENDHEX$$es
Boolean 		lvb_Inclui_Produto

Date			lvdt_Emissao,&
	 			lvdt_Vencimento,&
				lvdt_Emissao_Pedido
	  
Decimal		lvdc_Titulo,&
				lvdc_Valor_Fora_Prazo,&
				lvdc_Valor_Divergente,&
				lvdc_Juros

Decimal {2}	ldc_tot_div

Long			lvl_Linha,&
				lvl_Filial,&
				lvl_Nota,&
				lvl_Dias_Titulo,&
				lvl_Dias_Pedido,&
				lvl_Insert,&
				lvl_Dias_Divergente, &
				lvl_Tot_Notas, &
				lvl_Count, &
				lvl_Parte

String		lvs_DataWindow, &
				lvs_Especie,&
				lvs_Serie,&
				lvs_Fantasia,&
				lvs_Filial_Dist, &
				lvs_Projeto_Conexao		

//Procedimentos

of_divprz_verifica_distrib_ponderado (as_Distribuidora)

If ib_ponderado then
	lvs_DataWindow = 'ds_es108_divprz_nota_div_pond'
Else
	lvs_DataWindow = 'ds_es108_divprz_nota_div'
End If

ids_divprz_notas_sel.Reset ()
ads_notas_sel.Reset ()

If Not ads_notas_sel.of_ChangeDataObject (lvs_DataWindow, False) Then
	of_mensagem_processo ('Erro ao alterar a DS [' + lvs_DataWindow + '] - uo_es108_distribuidora_divergencia.of_divprz_processa_notas')
	Return False
End If

w_aguarde_3.wf_SetText ('Buscando as notas...', 4)

lvl_Tot_Notas = ids_divprz_notas.Retrieve (idt_Inicio, idt_Termino, as_distribuidora)

w_aguarde_3.uo_progress_2.of_SetMax (lvl_Tot_Notas)
w_aguarde_3.wf_SetText ('Processando ' + String (lvl_Tot_Notas) + ' notas', 4)
lvl_Parte = lvl_Tot_Notas / 5

For lvl_Linha = 1 To lvl_Tot_Notas
	If lvl_Parte = 0 then
		w_aguarde_3.uo_progress_2.of_SetProgress (lvl_Linha)
		w_aguarde_3.wf_SetText ('Processando nota ' + String (lvl_Linha) + ' de ' + String (lvl_Tot_Notas), 4)
	else
		If Mod (lvl_Linha - 1, lvl_Parte) = 0 or lvl_Linha = lvl_Tot_Notas then
			w_aguarde_3.uo_progress_2.of_SetProgress (lvl_Linha)
			w_aguarde_3.wf_SetText ('Processando nota ' + String (lvl_Linha) + ' de ' + String (lvl_Tot_Notas), 4)
		End if
	End if
	
	lvl_Filial          = ids_divprz_notas.Object.cd_filial               [lvl_Linha]
	lvl_Nota            = ids_divprz_notas.Object.nr_nf                   [lvl_Linha]
	lvs_Especie         = ids_divprz_notas.Object.de_especie              [lvl_Linha]
	lvs_Serie           = ids_divprz_notas.Object.de_serie                [lvl_Linha]
	lvdc_Titulo         = ids_divprz_notas.Object.vl_pagar                [lvl_Linha]
	lvs_Fantasia        = ids_divprz_notas.Object.nm_fantasia             [lvl_Linha]
	lvdt_Emissao_Pedido = Date(ids_divprz_notas.Object.dh_emissao_pedido [lvl_Linha])
	lvs_Projeto_Conexao = ids_divprz_notas.Object.de_projeto_conexao      [lvl_Linha]
	lvdt_Emissao 		  = Date(ids_divprz_notas.Object.dh_emissao         [lvl_Linha])
	lvdt_Vencimento     = Date(ids_divprz_notas.Object.dh_vencimento      [lvl_Linha])
	lvs_Filial_Dist     = ids_divprz_notas.Object.cd_filial_distribuidora [lvl_Linha]
	lvl_Dias_Titulo	  = DaysAfter(lvdt_Emissao, lvdt_Vencimento)
	
	lvb_Inclui_Produto  = False
	
	// Prazo ponderado
	If ib_ponderado then
		If Not of_divprz_calcula_prazo_ponderado(lvl_Filial, as_distribuidora, lvl_Nota, lvs_Especie, lvs_Serie, Ref lvl_Dias_Pedido) Then
			Return False
		End If
		
		// S$$HEX1$$f300$$ENDHEX$$ vai cobrar a diverg$$HEX1$$ea00$$ENDHEX$$ncia se os dias do vencimento for menor que o ponderado
		If lvl_Dias_Titulo < lvl_Dias_Pedido Then
			lvb_Inclui_Produto = True
		End IF
	Else
		// S$$HEX1$$f300$$ENDHEX$$ vai incluir se existir diverg$$HEX1$$ea00$$ENDHEX$$ncia
		If not of_divprz_verifica_divergencia(lvl_Filial, as_distribuidora, lvl_Nota, lvs_Especie, lvs_Serie, lvl_Dias_Titulo, Ref lvl_Dias_Pedido, Ref lvl_Count) Then
			Return False
		else
			If lvl_Count > 0 then
				lvb_Inclui_Produto = True
			End if
		End If
	End If
	
	If lvb_Inclui_Produto Then
		
		If Not of_divprz_filial_distribuidora (lvl_Filial, as_distribuidora, Ref lvs_Filial_Dist) Then
			Return False
		End If
		
		lvl_Insert = ads_notas_sel.InsertRow(0)
		
		ads_notas_sel.Object.cd_filial               [lvl_Insert]  = lvl_Filial
		ads_notas_sel.Object.cd_fornecedor           [lvl_Insert]  = as_distribuidora
		ads_notas_sel.Object.nr_nf                   [lvl_Insert]  = lvl_Nota
		ads_notas_sel.Object.de_especie              [lvl_Insert]  = lvs_Especie
		ads_notas_sel.Object.de_serie                [lvl_Insert]  = lvs_Serie
		ads_notas_sel.Object.nr_dias_pgto_titulo     [lvl_Insert]  = lvl_Dias_Titulo
		ads_notas_sel.Object.vl_titulo               [lvl_Insert]  = lvdc_Titulo
		ads_notas_sel.Object.dh_emissao_pedido       [lvl_Insert]  = lvdt_emissao_pedido
		ads_notas_sel.Object.nm_fantasia             [lvl_Insert]  = lvs_Fantasia
		ads_notas_sel.Object.cd_filial_distribuidora [lvl_Insert]  = lvs_Filial_Dist
		ads_notas_sel.Object.de_projeto_conexao      [lvl_Insert]  = lvs_Projeto_Conexao
				
		// Prazo ponderado
		If ib_ponderado Then
			
			lvl_Dias_Divergente 	   = lvl_Dias_Pedido - lvl_Dias_Titulo
			lvdc_Juros 					= lvl_Dias_Divergente * ipc_juros
			
			lvdc_Valor_Fora_Prazo 	= lvdc_Titulo
			lvdc_Valor_Divergente 	= Round(lvdc_Titulo * (lvdc_Juros / 100), 2)
			
			ads_notas_sel.Object.nr_prazo_ponderado [lvl_Insert]  = lvl_Dias_Pedido
		Else
			If Not of_divprz_calcula_valor_divergencia_nota(lvl_Filial, as_distribuidora, lvl_Nota, lvs_Especie, lvs_Serie, lvl_Dias_Titulo, Ref lvdc_Valor_Fora_Prazo, Ref lvdc_Valor_Divergente) Then
				Return False
			End If
		End If
		
		ads_notas_sel.Object.vl_fora_prazo  [lvl_Insert]  = lvdc_Valor_Fora_Prazo
		ads_notas_sel.Object.vl_divergencia [lvl_Insert]  = lvdc_Valor_Divergente
	End If
Next

If lvl_Insert > 0 then
	ldc_tot_div = ads_notas_sel.Object.cf_tot_ger_div [lvl_Insert]
	lvl_Insert  = ads_notas_sel.InsertRow (0)
	ads_notas_sel.Object.nm_fantasia    [lvl_Insert] = 'TOTAL DIVERGENTE'
	ads_notas_sel.Object.vl_divergencia [lvl_Insert] = ldc_tot_div
End if

Return True
end function

public function boolean of_salva_planilha (string as_tipo_planilha, string as_distribuidora, dc_uo_ds_base ads_planilha, ref string as_nome_arquivo);Long	ll_tot_lin

ll_tot_lin = ads_planilha.RowCount ()

If ll_tot_lin = 0 then
	as_nome_arquivo = ''
	Return True
End if

Choose case as_tipo_planilha
	case 'PRAZO'
		as_nome_arquivo = String (ii_ano_ref) + '-' + String (ii_mes_ref) + '_' + as_distribuidora + '_' + 'div prazo' +  + '_' + String (DateTime (Today (), Now ()), 'yyyymmddhhmmss')
	case 'NORMAL'
		as_nome_arquivo = String (ii_ano_ref) + '-' + String (ii_mes_ref) + '_' + as_distribuidora + '_' + 'div normal' +  + '_' + String (DateTime (Today (), Now ()), 'yyyymmddhhmmss')
	case 'CONEXAO'
		as_nome_arquivo = String (ii_ano_ref) + '-' + String (ii_mes_ref) + '_' + as_distribuidora + '_' + 'div conexao' +  + '_' + String (DateTime (Today (), Now ()), 'yyyymmddhhmmss')
End choose

If ll_tot_lin > 20000 then	//limite devido $$HEX1$$e000$$ENDHEX$$ limita$$HEX2$$e700e300$$ENDHEX$$o do tamanho do arquivo enviado por e-mail
	as_nome_arquivo = as_nome_arquivo + '.txt'
	If ads_planilha.SaveAs (is_Endereco_Arquivos + as_nome_arquivo, Text!, True) <> 1 then
		of_mensagem_processo ('Erro ao salvar o arquivo texto das diverg$$HEX1$$ea00$$ENDHEX$$ncias do tipo ' + as_tipo_planilha + ' da distribuidora ' + as_distribuidora + ' na pasta ' + is_Endereco_Arquivos)
		Return False
	End if
else
	as_nome_arquivo = as_nome_arquivo + '.xls'
	If ads_planilha.SaveAs (is_Endereco_Arquivos + as_nome_arquivo, Excel8!, True) <> 1 then
		of_mensagem_processo ('Erro ao salvar a planilha das diverg$$HEX1$$ea00$$ENDHEX$$ncias do tipo ' + as_tipo_planilha + ' da distribuidora ' + as_distribuidora + ' na pasta ' + is_Endereco_Arquivos)
		Return False
	End if
End if

Return True

end function

public function boolean of_divnor_processa_notas (string as_distribuidora, ref dc_uo_ds_base ads_notas_sel);//Declara$$HEX2$$e700f500$$ENDHEX$$es
Decimal {2}	ldc_tot_div, &
				i_vl_preco_unitario, &
				p1_vl_preco_unitario, &
				pc_desconto,&
				vl_outras_despesas, &
				p1_pc_repasse_icms, &
				dp_pc_repasse_icms, &
				vl_icms_st, &
				vl_icms_st_total

Decimal {2} cond_2, &
				ldc_preco_bruto_pedido

Decimal {4}	ldc_fator_conversao

Long			lvl_Tot_Notas, &
				lvl_Linha, &
				lvl_Insert, &
				qt_faturada, &
				lvl_Parte, &
				lvl_Pedido_Conexao

//Procedimentos

ads_notas_sel.Reset ()

w_aguarde_3.wf_SetText ('Buscando as notas...', 4)

lvl_Tot_Notas = ids_divnor_notas.Retrieve (idt_inicio, idt_termino, as_Distribuidora)

w_aguarde_3.uo_progress_2.of_SetMax (lvl_Tot_Notas)
w_aguarde_3.wf_SetText ('Processando ' + String (lvl_Tot_Notas) + ' notas', 4)
lvl_Parte = lvl_Tot_Notas / 5

For lvl_Linha = 1 To lvl_Tot_Notas
	If lvl_Parte = 0 then
		w_aguarde_3.uo_progress_2.of_SetProgress (lvl_Linha)
		w_aguarde_3.wf_SetText ('Processando nota ' + String (lvl_Linha) + ' de ' + String (lvl_Tot_Notas), 4)
	else
		If Mod (lvl_Linha - 1, lvl_Parte) = 0 or lvl_Linha = lvl_Tot_Notas then
			w_aguarde_3.uo_progress_2.of_SetProgress (lvl_Linha)
			w_aguarde_3.wf_SetText ('Processando nota ' + String (lvl_Linha) + ' de ' + String (lvl_Tot_Notas), 4)
		End if
	End if
	
	cond_2                 = ids_divnor_notas.Object.condicao_2            [lvl_Linha]
	ldc_preco_bruto_pedido = ids_divnor_notas.Object.vl_preco_bruto_pedido [lvl_Linha]
	ldc_fator_conversao    = ids_divnor_notas.Object.vl_fator_conversao    [lvl_Linha]
	lvl_Pedido_Conexao     = ids_divnor_notas.Object.nr_pedido_conexao     [lvl_Linha]
	
	If IsNull (ldc_preco_bruto_pedido) or &
		Not IsNull (lvl_Pedido_Conexao) or &
		ldc_fator_conversao <> 1         or &
		cond_2             <= idc_limite_inferior then
		Continue
	End if
	
	lvl_Insert = ads_notas_sel.InsertRow(0)
			
	ads_notas_sel.Object.dh_emissao                    [lvl_Insert] = ids_divnor_notas.Object.dh_emissao                    [lvl_Linha]
	ads_notas_sel.Object.cd_filial                     [lvl_Insert] = ids_divnor_notas.Object.cd_filial                     [lvl_Linha]
	ads_notas_sel.Object.cd_filial_distribuidora       [lvl_Insert] = ids_divnor_notas.Object.cd_filial_distribuidora       [lvl_Linha]
	ads_notas_sel.Object.cd_uf                         [lvl_Insert] = ids_divnor_notas.Object.cd_uf                         [lvl_Linha]
	ads_notas_sel.Object.nr_pedido_distribuidora       [lvl_Insert] = ids_divnor_notas.Object.nr_pedido_distribuidora       [lvl_Linha]
	ads_notas_sel.Object.nr_nf                         [lvl_Insert] = ids_divnor_notas.Object.nr_nf                         [lvl_Linha]
	ads_notas_sel.Object.de_especie                    [lvl_Insert] = ids_divnor_notas.Object.de_especie                    [lvl_Linha]
	ads_notas_sel.Object.de_serie                      [lvl_Insert] = ids_divnor_notas.Object.de_serie                      [lvl_Linha]
	ads_notas_sel.Object.cd_produto                    [lvl_Insert] = ids_divnor_notas.Object.cd_produto                    [lvl_Linha]
	ads_notas_sel.Object.cd_produto_distribuidora      [lvl_Insert] = ids_divnor_notas.Object.cd_produto_distribuidora      [lvl_Linha]
	ads_notas_sel.Object.de_produto                    [lvl_Insert] = ids_divnor_notas.Object.de_produto                    [lvl_Linha]
	ads_notas_sel.Object.vl_fator_conversao            [lvl_Insert] = ldc_fator_conversao
	ads_notas_sel.Object.qt_pedida                     [lvl_Insert] = ids_divnor_notas.Object.qt_pedida                     [lvl_Linha]
	ads_notas_sel.Object.vl_preco_bruto_pedido         [lvl_Insert] = ldc_preco_bruto_pedido
	ads_notas_sel.Object.pc_desconto_pedido            [lvl_Insert] = ids_divnor_notas.Object.pc_desconto_pedido            [lvl_Linha]
	ads_notas_sel.Object.pc_repasse_icms_pedido        [lvl_Insert] = ids_divnor_notas.Object.pc_repasse_icms_pedido        [lvl_Linha]
	ads_notas_sel.Object.vl_icms_st_pedido             [lvl_Insert] = ids_divnor_notas.Object.vl_icms_st_pedido             [lvl_Linha]
	ads_notas_sel.Object.vl_preco_final_pedido         [lvl_Insert] = ids_divnor_notas.Object.vl_preco_final_pedido         [lvl_Linha]
	ads_notas_sel.Object.qt_faturada_nota              [lvl_Insert] = ids_divnor_notas.Object.qt_faturada_nota              [lvl_Linha]
	ads_notas_sel.Object.vl_preco_nota                 [lvl_Insert] = ids_divnor_notas.Object.vl_preco_nota                 [lvl_Linha]
	ads_notas_sel.Object.pc_desconto_nota              [lvl_Insert] = ids_divnor_notas.Object.pc_desconto_nota              [lvl_Linha]
	ads_notas_sel.Object.vl_outras_despesas_nota       [lvl_Insert] = ids_divnor_notas.Object.vl_outras_despesas_nota       [lvl_Linha]
	ads_notas_sel.Object.vl_icms_st_nota               [lvl_Insert] = ids_divnor_notas.Object.vl_icms_st_nota               [lvl_Linha]
	ads_notas_sel.Object.vl_preco_final_nota           [lvl_Insert] = ids_divnor_notas.Object.vl_preco_final_nota           [lvl_Linha]
	ads_notas_sel.Object.divergencia                   [lvl_Insert] = ids_divnor_notas.Object.divergencia                   [lvl_Linha]
	ads_notas_sel.Object.divergencia_total             [lvl_Insert] = ids_divnor_notas.Object.divergencia_total             [lvl_Linha]
	ads_notas_sel.Object.nr_pedido_conexao             [lvl_Insert] = lvl_Pedido_Conexao
	ads_notas_sel.Object.pc_desconto_financeiro        [lvl_Insert] = ids_divnor_notas.Object.pc_desconto_financeiro        [lvl_Linha]
	ads_notas_sel.Object.vl_preco_final_ped_desc_finan [lvl_Insert] = ids_divnor_notas.Object.vl_preco_final_ped_desc_finan [lvl_Linha]
	
	ldc_tot_div += ids_divnor_notas.Object.divergencia_total [lvl_Linha]
	
Next

If lvl_Insert > 0 then
	lvl_Insert  = ads_notas_sel.InsertRow (0)
	ads_notas_sel.Object.de_produto        [lvl_Insert] = 'TOTAL DIVERGENTE'
	ads_notas_sel.Object.divergencia_total [lvl_Insert] = ldc_tot_div
End if

Return True
end function

public function boolean of_divcnx_processa_notas (string as_distribuidora, ref dc_uo_ds_base ads_notas_sel);//Declara$$HEX2$$e700f500$$ENDHEX$$es
Decimal {2}	ldc_tot_div, &
				ldc_diferenca, &
				ldc_diverg_total, &
				ldc_Preco_Unitario

Long			lvl_Tot_Notas, &
				lvl_Parte, &
				lvl_Linha, &
				lvl_Insert, &
				lvl_Pedido_Conexao

//Procedimentos

ads_notas_sel.Reset ()

w_aguarde_3.wf_SetText ('Buscando as notas...', 4)

lvl_Tot_Notas = ids_divcnx_notas.Retrieve (idt_inicio, idt_termino, as_Distribuidora)

w_aguarde_3.uo_progress_2.of_SetMax (lvl_Tot_Notas)
w_aguarde_3.wf_SetText ('Processando ' + String (lvl_Tot_Notas) + ' notas', 4)
lvl_Parte = lvl_Tot_Notas / 5

For lvl_Linha = 1 To lvl_Tot_Notas
	If lvl_Parte = 0 then
		w_aguarde_3.uo_progress_2.of_SetProgress (lvl_Linha)
		w_aguarde_3.wf_SetText ('Processando nota ' + String (lvl_Linha) + ' de ' + String (lvl_Tot_Notas), 4)
	else
		If Mod (lvl_Linha - 1, lvl_Parte) = 0 or lvl_Linha = lvl_Tot_Notas then
			w_aguarde_3.uo_progress_2.of_SetProgress (lvl_Linha)
			w_aguarde_3.wf_SetText ('Processando nota ' + String (lvl_Linha) + ' de ' + String (lvl_Tot_Notas), 4)
		End if
	End if
	
	lvl_Pedido_Conexao = ids_divcnx_notas.Object.nr_pedido_conexao [lvl_Linha]
	ldc_Preco_Unitario = ids_divcnx_notas.Object.vl_preco_unitario [lvl_Linha]
	ldc_diferenca      = ids_divcnx_notas.Object.diferenca         [lvl_Linha]
	ldc_diverg_total   = ids_divcnx_notas.Object.divergencia_total [lvl_Linha]
	
	If IsNull (lvl_Pedido_Conexao)                       or &
		ldc_Preco_Unitario         <= 0                   or &
		ldc_diferenca              <= idc_limite_inferior or &
		ldc_diverg_total           <= 0 then
		Continue
	End if
	
	lvl_Insert = ads_notas_sel.InsertRow(0)
	
	ads_notas_sel.Object.dh_emissao                 [lvl_Insert] = ids_divcnx_notas.Object.dh_emissao                 [lvl_Linha]
	ads_notas_sel.Object.cd_filial                  [lvl_Insert] = ids_divcnx_notas.Object.cd_filial                  [lvl_Linha]
	ads_notas_sel.Object.cd_uf                      [lvl_Insert] = ids_divcnx_notas.Object.cd_uf                      [lvl_Linha]
	ads_notas_sel.Object.nr_pedido_distribuidora    [lvl_Insert] = ids_divcnx_notas.Object.nr_pedido_distribuidora    [lvl_Linha]
	ads_notas_sel.Object.nr_nf                      [lvl_Insert] = ids_divcnx_notas.Object.nr_nf                      [lvl_Linha]
	ads_notas_sel.Object.de_especie                 [lvl_Insert] = ids_divcnx_notas.Object.de_especie                 [lvl_Linha]
	ads_notas_sel.Object.de_serie                   [lvl_Insert] = ids_divcnx_notas.Object.de_serie                   [lvl_Linha]
	ads_notas_sel.Object.cd_produto                 [lvl_Insert] = ids_divcnx_notas.Object.cd_produto                 [lvl_Linha]
	ads_notas_sel.Object.cd_produto_distribuidora   [lvl_Insert] = ids_divcnx_notas.Object.cd_produto_distribuidora   [lvl_Linha]
	ads_notas_sel.Object.de_produto                 [lvl_Insert] = ids_divcnx_notas.Object.de_produto                 [lvl_Linha]
	ads_notas_sel.Object.vl_fator_conversao         [lvl_Insert] = ids_divcnx_notas.Object.vl_fator_conversao         [lvl_Linha]
	ads_notas_sel.Object.qt_pedida                  [lvl_Insert] = ids_divcnx_notas.Object.qt_pedida                  [lvl_Linha]
	ads_notas_sel.Object.vl_preco_base_bruto        [lvl_Insert] = ids_divcnx_notas.Object.vl_preco_base_bruto        [lvl_Linha]
	ads_notas_sel.Object.pc_desconto_base_lab       [lvl_Insert] = ids_divcnx_notas.Object.pc_desconto_base_lab       [lvl_Linha]
	ads_notas_sel.Object.pc_desconto_base_adicional [lvl_Insert] = ids_divcnx_notas.Object.pc_desconto_base_adicional [lvl_Linha]
	ads_notas_sel.Object.pc_repasse_icms_base       [lvl_Insert] = ids_divcnx_notas.Object.pc_repasse_icms_base       [lvl_Linha]
	ads_notas_sel.Object.vl_preco_base_liquido      [lvl_Insert] = ids_divcnx_notas.Object.vl_preco_base_liquido      [lvl_Linha]
	ads_notas_sel.Object.vl_preco_bruto_pedido      [lvl_Insert] = ids_divcnx_notas.Object.vl_preco_bruto_pedido      [lvl_Linha]
	ads_notas_sel.Object.pc_desconto_lab            [lvl_Insert] = ids_divcnx_notas.Object.pc_desconto_lab            [lvl_Linha]
	ads_notas_sel.Object.pc_desconto_adicional      [lvl_Insert] = ids_divcnx_notas.Object.pc_desconto_adicional      [lvl_Linha]
	ads_notas_sel.Object.pc_repasse_icms            [lvl_Insert] = ids_divcnx_notas.Object.pc_repasse_icms            [lvl_Linha]
	ads_notas_sel.Object.vl_preco_final_pedido      [lvl_Insert] = ids_divcnx_notas.Object.vl_preco_final_pedido      [lvl_Linha]
	ads_notas_sel.Object.qt_faturada_nota           [lvl_Insert] = ids_divcnx_notas.Object.qt_faturada_nota           [lvl_Linha]
	ads_notas_sel.Object.vl_preco_nota              [lvl_Insert] = ids_divcnx_notas.Object.vl_preco_nota              [lvl_Linha]
	ads_notas_sel.Object.pc_desconto_nota           [lvl_Insert] = ids_divcnx_notas.Object.pc_desconto_nota           [lvl_Linha]
	ads_notas_sel.Object.vl_preco_final_nota        [lvl_Insert] = ids_divcnx_notas.Object.vl_preco_final_nota        [lvl_Linha]
	ads_notas_sel.Object.divergencia                [lvl_Insert] = ids_divcnx_notas.Object.divergencia                [lvl_Linha]
	ads_notas_sel.Object.divergencia_total          [lvl_Insert] = ldc_diverg_total
	
	ldc_tot_div += ldc_diverg_total
	
Next

If lvl_Insert > 0 then
	lvl_Insert  = ads_notas_sel.InsertRow (0)
	ads_notas_sel.Object.de_produto        [lvl_Insert] = 'TOTAL DIVERGENTE'
	ads_notas_sel.Object.divergencia_total [lvl_Insert] = ldc_tot_div
End if

Return True
end function

public subroutine of_divprz_verifica_distrib_ponderado (string as_distribuidora);String ls_distribuidoras_ponderadas = ',053401754,053404408,053405274,053405357,053405364,053406168,053406226,'

ib_ponderado = Pos (ls_distribuidoras_ponderadas, ',' + as_distribuidora + ',') > 0

Return
end subroutine

public function boolean of_busca_destinatarios (string as_distribuidora, ref string as_para[], ref string as_copia[]);dc_uo_ds_base	lds_Contato
Integer			li_dest, &
					li_linha
String			ls_Email

lds_Contato = Create dc_uo_ds_base

Try
	//Contatos comercias da distribuidora (destinat$$HEX1$$e100$$ENDHEX$$rios principais)
	If not lds_Contato.of_ChangeDataObject ('ds_es108_contato_comercial', False) then
		of_mensagem_processo ('Erro ao alterar a DS [ds_es108_contato_comercial] - uo_es108_distribuidora_divergencia.of_busca_destinatarios')
		Return False
	End if
	
	li_dest = lds_Contato.Retrieve (as_distribuidora)
	
	Choose case li_dest
		case is < 0
			of_mensagem_processo ('Erro na obten$$HEX2$$e700e300$$ENDHEX$$o dos contatos comerciais da distribuidora ' + as_distribuidora + ': ' + SQLCA.SQLErrText)
			Return False
		case 0
			of_mensagem_processo ('N$$HEX1$$e300$$ENDHEX$$o foram encontrados contatos comerciais para a distribuidora ' + as_distribuidora)
			//Segue em frente assim mesmo. As planilhas ser$$HEX1$$e300$$ENDHEX$$o enviadas para o comprador respons$$HEX1$$e100$$ENDHEX$$vel
	End choose
	
	For li_linha = 1 to li_dest
		as_para [li_linha] = lds_Contato.Object.de_email [li_linha]
	Next
	
	lds_Contato.Reset ()
	
	//Compradores encarregados das diverg$$HEX1$$ea00$$ENDHEX$$ncias da distribuidora (destinat$$HEX1$$e100$$ENDHEX$$rios em c$$HEX1$$f300$$ENDHEX$$pia)
	If not lds_Contato.of_ChangeDataObject ('ds_es108_contato_comprador', False) then
		of_mensagem_processo ('Erro ao alterar a DS [ds_es108_contato_comprador] - uo_es108_distribuidora_divergencia.of_busca_destinatarios')
		Return False
	End if
	
	li_dest = lds_Contato.Retrieve (as_distribuidora)
	
	Choose case li_dest
		case is < 0
			of_mensagem_processo ('Erro na obten$$HEX2$$e700e300$$ENDHEX$$o dos compradores respons$$HEX1$$e100$$ENDHEX$$veis por diverg$$HEX1$$ea00$$ENDHEX$$ncias na distribuidora ' + as_distribuidora + ': ' + SQLCA.SQLErrText)
			Return False
		case 0
			of_mensagem_processo ('N$$HEX1$$e300$$ENDHEX$$o foram encontrados compradores respons$$HEX1$$e100$$ENDHEX$$veis por diverg$$HEX1$$ea00$$ENDHEX$$ncias na distribuidora ' + as_distribuidora)
			Return False
	End choose
	
	For li_linha = 1 to li_dest
		ls_Email = lds_Contato.Object.de_endereco_email [li_linha]
		If IsNull (ls_Email) or ls_Email = '' then
			of_mensagem_processo ('O comprador respons$$HEX1$$e100$$ENDHEX$$vel pela distribuidora ' + as_distribuidora + ' est$$HEX1$$e100$$ENDHEX$$ sem e-mail registrado no cadastro de usu$$HEX1$$e100$$ENDHEX$$rios.')
			Return False
		End if
		as_copia [li_linha] = lds_Contato.Object.de_endereco_email [li_linha]
	Next
	
	If UpperBound (as_para []) = 0 then
		as_para [] = as_copia []
	End if
	
Finally
	Destroy lds_Contato
End Try

Return True
end function

public subroutine of_mensagem_processo (string as_erro_msg);// DECLARA$$HEX2$$c700d500$$ENDHEX$$ES

String	ls_Msg

s_email	lst_Email					

// PROCEDIMENTOS

ls_Msg =	'<b>ATEN$$HEX2$$c700c300$$ENDHEX$$O!!!!!'                                   + '<br><br>' + &
			'<b>Envio de diverg$$HEX1$$ea00$$ENDHEX$$ncias para as distribuidoras'   + '<br></b>' + &
			'<b>Sistema COMPRAS'                                + '<br></b>' + &
			'<b>Mensagem: ' + as_erro_msg                       + '<br></b>'
			
lst_Email.ps_mensagem	= ls_Msg
lst_Email.pb_assinatura = True

gf_ge202_envia_email_padrao (318, lst_Email)

Return
end subroutine

public function boolean of_cria_ds ();ids_divprz_notas         = Create dc_uo_ds_base
ids_divprz_notas_sel     = Create dc_uo_ds_base
ids_divprz_prod_nota_div = Create dc_uo_ds_base
ids_divnor_notas         = Create dc_uo_ds_base
ids_divnor_notas_sel     = Create dc_uo_ds_base
ids_divcnx_notas         = Create dc_uo_ds_base
ids_divcnx_notas_sel     = Create dc_uo_ds_base

//Diverg$$HEX1$$ea00$$ENDHEX$$ncia de prazo
If Not ids_divprz_notas.of_ChangeDataObject ('ds_es108_divprz_notas', False) then
	of_mensagem_processo ('Erro ao alterar a DS [ds_es108_divprz_notas] - uo_es108_distribuidora_divergencia.of_cria_ds')
	Return False
End if

If Not ids_divprz_prod_nota_div.of_ChangeDataObject ('ds_es108_divprz_prod_nota_div', False) Then
	of_mensagem_processo ('Erro ao alterar a DS [ds_es108_divprz_prod_nota_div] - uo_es108_distribuidora_divergencia.of_cria_ds')
	Return False
End If

//Diverg$$HEX1$$ea00$$ENDHEX$$ncia normal
If Not ids_divnor_notas.of_ChangeDataObject('ds_es108_divnor_notas', False) Then
	of_mensagem_processo ('Erro ao alterar a DS [ds_es108_divnor_notas] - uo_es108_distribuidora_divergencia.of_cria_ds')
	Return False
End If

If Not ids_divnor_notas_sel.of_ChangeDataObject ('ds_es108_divnor_notas_sel', False) Then
	of_mensagem_processo ('Erro ao alterar a DS [ds_es108_divnor_notas_sel] - uo_es108_distribuidora_divergencia.of_cria_ds')
	Return False
End If

//Diverg$$HEX1$$ea00$$ENDHEX$$ncia de conex$$HEX1$$e300$$ENDHEX$$o
If Not ids_divcnx_notas.of_ChangeDataObject ('ds_es108_divcnx_notas', False) Then
	of_mensagem_processo ('Erro ao alterar a DS [ds_es108_divcnx_notas] - uo_es108_distribuidora_divergencia.of_cria_ds')
	Return False
End If

If Not ids_divcnx_notas_sel.of_ChangeDataObject ('ds_es108_divcnx_notas_sel', False) Then
	of_mensagem_processo ('Erro ao alterar a DS [ds_es108_divcnx_notas] - uo_es108_distribuidora_divergencia.of_cria_ds')
	Return False
End If

Return True
end function

public function boolean of_divprz_verifica_divergencia (long al_filial, string as_fornecedor, long al_nota, string as_especie, string as_serie, long al_dias_pgto, ref long al_dias_nota, ref long al_count);Long lvl_Count

Select count(*), Max(nr_dias_pagamento)
Into :lvl_Count, :al_Dias_Nota
From	nf_compra n,
	 	item_nf_compra i,
	  	pedido_distribuidora_produto d
Where i.cd_filial						= :al_Filial
  	and i.cd_fornecedor				= :as_Fornecedor
  	and i.nr_nf							= :al_Nota
  	and i.de_especie					= :as_Especie
  	and i.de_serie						= :as_Serie
	and i.cd_filial					= n.cd_filial
   and i.cd_fornecedor				= n.cd_fornecedor
  	and i.nr_nf							= n.nr_nf
  	and i.de_especie					= n.de_especie
  	and i.de_serie						= n.de_serie
	and d.cd_filial					= n.cd_filial
  	and d.nr_pedido_distribuidora = n.nr_pedido_distribuidora
  	and d.cd_produto					= i.cd_produto
   and d.nr_dias_pagamento 		> :al_Dias_Pgto
Using SqlCa;

If SqlCa.SqlCode = -1 Then
	of_mensagem_processo ('Erro na verifica$$HEX2$$e700e300$$ENDHEX$$o do prazo de pagamento: ' + SQLCA.SQLErrText)
	Return False
Else
	// Se n$$HEX1$$e300$$ENDHEX$$o tiver nenhum produto com prazo superior ao do titulo n$$HEX1$$e300$$ENDHEX$$o vai incluir
	If IsNull(lvl_Count) or lvl_Count = 0 Then
		al_count = 0
	Else
		al_count = lvl_Count
	End If
End If

Return True
end function

public function boolean of_compacta_arquivos (string as_distribuidora, string as_nm_arquivo_zip, string as_nm_arquivo_div);String	ls_Error

If as_nm_arquivo_div <> '' then
	iuo_Zip.of_Zip_Destino (is_Endereco_Arquivos + as_nm_arquivo_zip)
	iuo_Zip.of_Zip_Origem  (is_Endereco_Arquivos + as_nm_arquivo_div)
	ls_Error = iuo_Zip.of_Zip ()
	
	If ls_Error <> '' then
		of_mensagem_processo (ls_Error)
		Return False
	End if
End if

Return True
end function

public function boolean of_envia_planilhas (string as_distribuidora, string as_nm_fantasia);// DECLARA$$HEX2$$c700d500$$ENDHEX$$ES

Integer	li_anexo

Long		ll_tam

String	ls_Msg, &
			ls_para [], &
			ls_copia [], &
			ls_nm_arquivo_zip

s_email	lst_Email

// PROCEDIMENTOS

ls_nm_arquivo_zip = String (ii_ano_ref) + '-' + String (ii_mes_ref) + '_' + as_distribuidora + '_' + String (DateTime (Today (), Now ()), 'yyyymmddhhmmss') + '.zip'

If is_arquivo_conexao <> '' then
	If not of_compacta_arquivos (as_distribuidora, ls_nm_arquivo_zip, is_arquivo_conexao) then
		Return False
	End if
End if

If is_arquivo_normal <> '' then
	If not of_compacta_arquivos (as_distribuidora, ls_nm_arquivo_zip, is_arquivo_normal) then
		Return False
	End if
End if

If is_arquivo_prazo <> '' then
	If not of_compacta_arquivos (as_distribuidora, ls_nm_arquivo_zip, is_arquivo_prazo) then
		Return False
	End if
End if

If not FileExists (is_Endereco_Arquivos + ls_nm_arquivo_zip) then
	//N$$HEX1$$e300$$ENDHEX$$o foram encontradas diverg$$HEX1$$ea00$$ENDHEX$$ncias para a distribuidora
	Return True
else
	lst_Email.ps_anexo [1] = is_Endereco_Arquivos + ls_nm_arquivo_zip
End if

lst_Email.ps_assunto    = 'DIVERG$$HEX1$$ca00$$ENDHEX$$NCIA DISTRIBUIDORA LOJAxLOJA'
lst_Email.ps_mensagem	= 'Prezados(as),' + '<br><br>' + &
									'Segue diverg$$HEX1$$ea00$$ENDHEX$$ncia gerada do per$$HEX1$$ed00$$ENDHEX$$odo m$$HEX1$$ea00$$ENDHEX$$s ' + String (ii_mes_ref) + '/' + String (ii_ano_ref) + ' para a distribuidora ' + &
									as_distribuidora + '-' + as_nm_fantasia + '. ' + &
									'Por gentileza, analisar as informa$$HEX2$$e700f500$$ENDHEX$$es e retornar com a tratativa referente ao pagamento desse d$$HEX1$$e900$$ENDHEX$$bito.' + '<br><br>' + &
									'<b>' + 'Pedimos a compreens$$HEX1$$e300$$ENDHEX$$o quanto ao retorno das an$$HEX1$$e100$$ENDHEX$$lises dentro do per$$HEX1$$ed00$$ENDHEX$$odo de 1 m$$HEX1$$ea00$$ENDHEX$$s (contando a partir da data da cobran$$HEX1$$e700$$ENDHEX$$a enviada), ' + &
									'para assim podermos verificar e comparar com o arquivo de pre$$HEX1$$e700$$ENDHEX$$o enviado do per$$HEX1$$ed00$$ENDHEX$$odo, caso houver algum erro de informa$$HEX2$$e700e300$$ENDHEX$$o. ' + &
									'Se n$$HEX1$$e300$$ENDHEX$$o houver retorno das an$$HEX1$$e100$$ENDHEX$$lises dentro do per$$HEX1$$ed00$$ENDHEX$$odo, n$$HEX1$$e300$$ENDHEX$$o conseguiremos mais puxar o arquivo enviado, assim estaremos considerando o valor gerado.' + '</b>'
lst_Email.pb_assinatura = True

If not of_busca_destinatarios (as_distribuidora, Ref ls_para [], Ref ls_copia []) then
	Return False
End if

lst_Email.ps_to [] = ls_para  []
lst_Email.ps_cc [] = ls_copia []

If Not gf_ge202_envia_email_padrao (319, lst_Email) Then
	of_mensagem_processo ('Erro no envio do email para a distribuidora ' + as_distribuidora + '-' + as_nm_fantasia)
	Return False
End if

Return True
end function

on uo_es108_distribuidora_divergencia.create
call super::create
TriggerEvent( this, "constructor" )
end on

on uo_es108_distribuidora_divergencia.destroy
TriggerEvent( this, "destructor" )
call super::destroy
end on

