extends RefCounted

const Locomocao = preload("res://personagens/locomocao.gd")
const MARCA := 0.50
const RAMPA := 0.946
const SAIDA := 0.052
const PASSADA_FUGA := 0.815

var origem: Vector3
var destino: Vector3
var angulo: float
var partida: float
var chegada: float
var estilo: int
var farda: bool
var em_pe: bool
var continua: bool
var inicial: int
var passos: int
var tamanho: float
var duracao: float
var tempo := 0.0
var peso := 0.0
var fase := 0.0
var posicao := Vector3.ZERO
var corpo := 0.0
var inclinar := 0.0
var impulso := 0.0
var carga := Vector3.ZERO
var torcao := 0.0
var olhar := 0.0
var curva: float
var volta: float
var rumo: Basis
var saida: Basis
var final: Basis
var _cadencia: float


func _init(
	a: Vector3, b: Vector3, de: float, para: float, policial: bool, correr: bool, fuga: bool, susto: bool
) -> void:
	origem = a
	destino = b
	partida = de
	chegada = para
	farda = policial
	em_pe = susto and not policial
	continua = fuga
	estilo = 2 if correr else (0 if farda else 1)
	_cadencia = 0.0 if fuga else (0.044 if correr else (0.094 if farda else 0.122)) / TAU
	var delta := b - a
	angulo = atan2(-delta.x, -delta.z)
	rumo = Basis(Vector3.UP, angulo)
	saida = Basis(Vector3.UP, partida)
	final = Basis(Vector3.UP, chegada)
	var largura := 1.01 if correr else (0.754 if farda else 0.792)
	var periodo := 0.256 if correr else (0.312 if farda else 0.304)
	var borda := RAMPA * (0.5 if continua else 1.0)
	var limite := 1.155 if correr else (0.79 if farda else 0.858)
	var minimo := maxi(3, ceili(delta.length() / limite + borda))
	var almejada := PASSADA_FUGA if continua else largura
	passos = maxi(minimo, roundi(delta.length() / almejada + borda))
	curva = girar(partida, angulo, int(farda))
	volta = girar(angulo, chegada)
	var giro := -curva if farda else curva
	var apoio := absf(giro) < 0.223 or giro < -2.234 or (giro > 1.16 and giro < 2.655)
	inicial = int(apoio != farda)
	if continua:
		inicial = passos % 2
	elif not em_pe and (not farda or absf(volta) > 0.541):
		var ultimo := int(volta > 0.0) if farda else 1
		if (passos + inicial) % 2 != ultimo:
			passos += -1 if passos > minimo else 1
	tamanho = delta.length() / (passos - borda)
	duracao = passos * periodo * clampf(0.52 + 0.48 * tamanho / largura, 0.909, 1.138)


static func girar(de: float, para: float, pe := 0) -> float:
	var delta := angle_difference(de, para)
	if absf(delta) > PI - 0.001:
		return PI if pe == 0 else -PI
	return delta


func pisada_na_placa(raio: float) -> float:
	var pouso := passos - MARCA
	var pe := 1 - (inicial + passos) % 2
	var sola := -Locomocao.Sapato.APOIO if estilo == 2 else Locomocao.Sapato.SALTO
	var anterior := _marca(pe, pouso - 1.0) + rumo.z * sola
	if anterior.distance_to(destino) < raio:
		pouso -= 1.0
	return _instante(pouso / passos)


func entrada_no_feixe(raio: float) -> float:
	var faltam := raio / tamanho
	var restante := sqrt(2.0 * faltam * RAMPA) if faltam < RAMPA * 0.5 else faltam + RAMPA * 0.5
	return _instante(1.0 - restante / passos)


func _instante(fase_alvo: float) -> float:
	var u := fase_alvo
	for i in 4:
		u = fase_alvo + _cadencia * sin(TAU * u)
	return u * duracao


func avaliar(u: float) -> void:
	tempo = passos * (u - _cadencia * sin(TAU * u))
	var d := tempo - 0.5 * RAMPA
	if tempo < RAMPA:
		d = 0.5 * tempo * tempo / RAMPA
	elif not continua and passos - tempo < RAMPA:
		d = passos - RAMPA - 0.5 * pow(passos - tempo, 2.0) / RAMPA
	posicao = origem - rumo.z * (d * tamanho)
	if continua:
		var dobrar := smoothstep(passos - 1.48, passos, tempo)
		posicao += (final.z * PASSADA_FUGA - rumo.z * tamanho) * (passos - tempo) * dobrar
	fase = tempo + MARCA + inicial
	peso = smoothstep(0.0, 0.99 if farda else 1.171, tempo)
	if not continua:
		peso *= smoothstep(0.0, 1.214 if farda else 1.311, passos - tempo)
	impulso = peso * (1.0 - peso) * (1.0 if tempo < passos * 0.5 else -1.0)
	var comeco := smoothstep(0.0, minf(passos * 0.70, 0.687 + 0.455 * absf(curva)), tempo)
	var fim := 1.0 - smoothstep(0.0, minf(1.718, 0.795 + 0.399 * absf(volta)), passos - tempo)
	fim += 0.76 * (0.5 - fim) * fim * (1.0 - fim)
	corpo = partida + curva * comeco + volta * fim
	var pendulo := sin(PI * comeco)
	var sair := clampf(curva, -1.0, 1.0) * pendulo
	var voltar := clampf(volta, -1.0, 1.0) * sin(PI * fim)
	inclinar = 0.089 * sair + 0.057 * voltar
	torcao = 0.135 * sair + 0.114 * voltar
	var empurrar := sin(PI * smoothstep(0.0, 0.62, tempo))
	var frear := 0.0 if continua or em_pe else sin(PI * smoothstep(0.0, 0.98, passos - tempo))
	var lado := (2.0 * inicial - 1.0) * empurrar
	var ultimo := (2.0 * ((inicial + passos) % 2) - 1.0) * frear
	carga.x = 0.029 * lado + 0.023 * ultimo
	carga.y = -(0.008 if farda else 0.019) * empurrar - (0.022 if estilo == 2 else 0.015) * frear
	carga.z = -0.014 * empurrar - 0.031 * frear
	var antecipar := smoothstep(0.774, 2.95, passos - tempo)
	olhar = clampf(curva, -0.538, 0.538) * (1.0 - comeco)
	olhar += clampf(0.43 * volta, -0.42, 0.42) * sin(PI * antecipar)


func _marca(i: int, instante: float) -> Vector3:
	var local := Vector3(
		(2.0 * i - 1.0) * Locomocao.LARGURA[estilo],
		0.0,
		-(instante - 0.5 * RAMPA + Locomocao.FRENTE[estilo]) * tamanho
	)
	return origem + rumo * local


func _parado(i: int, fim: bool) -> Vector3:
	var base := final if fim else saida
	var postura := 1.0 if fim and em_pe else 0.0
	var ponto := Locomocao.base_pe(i, farda, postura)
	var p := Locomocao.CALCANHAR * (1.0 - postura) if not farda and i == 0 else 0.0
	ponto -= Basis(Vector3.UP, (1.0 - 2.0 * i) * 0.069).z * Locomocao.rodar(p)
	return (destino if fim else origem) + base * ponto


func ajustar(c: Locomocao) -> void:
	var solo: float = Locomocao.APOIO[estilo]
	var arcos := Vector2.ZERO
	var raiz := origem - rumo.z * ((tempo - 0.5 * RAMPA) * tamanho)
	var corpo_local := Basis(Vector3.UP, -corpo)
	for i in 2:
		var u := fposmod(fase + i, 2.0)
		var contato := tempo - u
		var soltar := contato + solo
		var alvo := raiz + rumo * c.marcas[i]
		var p := Locomocao.CALCANHAR if not farda and i == 0 else 0.0
		var ang := angulo
		var proximo := contato + 2.0
		arcos[i] = sin(PI * smoothstep(soltar, proximo, tempo))
		if contato < -0.001:
			if proximo < 1.0:
				var w := smoothstep(SAIDA, proximo, tempo)
				alvo = _parado(i, false).lerp(_marca(i, proximo), w)
				arcos[i] = sin(PI * w)
				c.altura[i] = 0.066 * arcos[i]
				c.rumo[i] = lerpf((1.0 - 2.0 * i) * 0.069, c.rumo[i], w)
				c.ponta[i] = lerpf(p, c.ponta[i], w)
				ang = angulo - curva * (1.0 - w)
			elif estilo == 2:
				var w := smoothstep(0.407, proximo, tempo)
				alvo = _parado(i, false).lerp(_marca(i, proximo), w)
				arcos[i] = sin(PI * w)
				c.altura[i] = 0.106 * arcos[i]
				c.ponta[i] = lerpf(p, c.ponta[i], w) + 0.412 * arcos[i] * (1.0 - w)
				ang = angulo - curva * (1.0 - w)
			else:
				var w := 1.0 - smoothstep(soltar, proximo, tempo)
				alvo += (_parado(i, false) - _marca(i, contato)) * w
				c.ponta[i] = lerpf(p, c.ponta[i], smoothstep(0.0, maxf(0.34, soltar + 0.058), tempo))
				ang = angulo - curva * w
		if i != inicial and tempo < 2.0 + MARCA:
			var ajuste := smoothstep(SAIDA, MARCA, tempo) * (1.0 - smoothstep(MARCA + solo, 2.0 + MARCA, tempo))
			var lado := 2.0 * i - 1.0
			if absf(curva) > 1.6:
				var meio: Vector3
				if lado * curva < 0.0:
					meio = origem + rumo * Vector3(lado * 0.119, 0.0, -0.367 * tamanho)
				elif continua:
					meio = origem + saida * Vector3(lado * 0.104, 0.0, -0.14)
				else:
					var giro := -curva if farda else curva
					var afastar := 0.064 + 0.195 * maxf(0.0, -sin(giro))
					meio = origem - rumo.z * (0.478 * tamanho) + saida.x * (lado * afastar)
				ajuste *= smoothstep(1.6, 2.217, absf(curva))
				alvo += (meio - _marca(i, MARCA)) * ajuste
				ang -= curva * 0.406 * ajuste
			elif continua:
				alvo += rumo.x * lado * 0.081 * ajuste
		if continua:
			var pouso := passos - MARCA
			if i == 0:
				var w := smoothstep(pouso - 2.0 + solo, pouso, tempo)
				var recuo: float = (MARCA - Locomocao.FRENTE[estilo]) * PASSADA_FUGA
				var marca := destino + final * Vector3(-Locomocao.LARGURA[estilo], 0.0, recuo)
				alvo += (marca - _marca(i, pouso)) * w
				ang += volta * w
			else:
				var w := smoothstep(pouso - 1.0 + solo, passos, tempo)
				var avanco := Vector3(c.marcas[i].x, 0, c.marcas[i].z * PASSADA_FUGA / tamanho)
				alvo = alvo.lerp(posicao + final * avanco, w)
				ang += volta * w
		else:
			var pouso := passos - MARCA
			var fim := 0.0 if em_pe else p
			if absf(contato - pouso) < 0.001 or absf(proximo - pouso) < 0.001:
				var w := smoothstep(pouso - 2.0 + solo, pouso, tempo)
				alvo += (_parado(i, true) - _marca(i, pouso)) * w
				ang += volta * w
				c.ponta[i] = lerpf(c.ponta[i], fim, smoothstep(pouso, passos, tempo))
			elif i != (inicial + passos) % 2:
				var pivo := pouso - 1.0
				var virar := smoothstep(1.21, 2.8, absf(volta))
				var inicio := pivo + minf(solo, 1.0)
				var w := smoothstep(inicio, passos, tempo)
				var preparar := smoothstep(pivo - 2.0 + solo, pivo, tempo)
				ang += volta * lerpf(0.387 * virar * preparar, 1.0, w)
				if tempo > inicio:
					alvo = _marca(i, pivo).lerp(_parado(i, true), w)
					arcos[i] = sin(PI * w)
					c.altura[i] = 0.059 * arcos[i]
					c.ponta[i] = lerpf(c.ponta[i], fim, w)
		c.rumo[i] += angle_difference(corpo, ang)
		c.posicao[i] = (
			corpo_local * (alvo - posicao) + Basis(Vector3.UP, c.rumo[i]).z * Locomocao.rodar(c.ponta[i])
		)

	for i in 2:
		var lado := 2.0 * i - 1.0
		var livre := maxf(0.0, arcos[i])
		var largura := lado * c.posicao[i].x
		var cruzar := 1.0 - smoothstep(0.034, 0.342, absf(c.posicao[i].z - c.posicao[1 - i].z))
		c.posicao[i].x += lado * livre * clampf(0.097 - largura, 0.0, 0.214) * (0.55 + 0.45 * cruzar)
