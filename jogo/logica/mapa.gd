extends RefCounted

enum { PRIMEIRA, TROCA, VIGILIA, JARDIM, ECOS, ASTROS, ECLIPSE, CONTRATEMPO }

const RONDAS := [
	{"sala": "Galeria da Lua", "nome": "Primeira ronda", "inicio": "P", "meta": 5},
	{"sala": "Galeria da Lua", "nome": "Troca da guarda", "inicio": "C", "meta": 6},
	{"sala": "Galeria da Lua", "nome": "Última vigília", "inicio": "F", "meta": 15},
	{"sala": "Jardim de Inverno", "nome": "Flor de vidro", "inicio": "C", "meta": 7},
	{"sala": "Salão dos Ecos", "nome": "O último acorde", "inicio": "P", "meta": 8},
	{"sala": "Observatório", "nome": "Entre órbitas", "inicio": "R", "meta": 10},
	{"sala": "Cúpula da Noite", "nome": "Eclipse", "inicio": "Q", "meta": 13},
	{"sala": "Cúpula da Noite", "nome": "Contratempo", "inicio": "Q", "meta": 11},
]
const ORDEM := [PRIMEIRA, TROCA, JARDIM, ECOS, ASTROS, CONTRATEMPO, ECLIPSE, VIGILIA]
const PASSADEIRA := Rect2(3.95, -3.27, 1.40, 6.54)
const RAIO_PONTE := 2.061

const POSICOES := {
	"E": Vector3(-6.48, 0, 0),
	"A": Vector3(-4.17, 0, 0),
	"B": Vector3(-4.65, 0, -2.62),
	"D": Vector3(-4.65, 0, 2.63),
	"V": Vector3(0, 0, -2.62),
	"R": Vector3(0, 0, 0),
	"F": Vector3(0, 0, 2.63),
	"Q": Vector3(4.65, 0, -2.62),
	"P": Vector3(4.65, 0, 0),
	"C": Vector3(4.65, 0, 2.63),
	"S": Vector3(6.93, 0, 1.0)
}
const LOCAIS = {
	"E": "Entrada",
	"B": "Busto",
	"D": "Depósito",
	"V": "Vitrine",
	"R": "Rotunda",
	"F": "Fonte",
	"Q": "Quadros",
	"P": "Passarela",
	"C": "Corredor",
	"S": "Saída"
}
const CUSTO_PORTA := 2
const PORTA := "VR"
const DUTO := "BD"
const SERVICO := "DR"
const ROTAS := ["EB", "ED", "BV", "VQ", "QP", "RP", "PC", "CF", "FR", "FD", "PS", "CS", PORTA, DUTO, SERVICO]
const PATRULHA := {"C": "P", "P": "R", "R": "F", "F": "C"}
const LUZ := {"C": ["F", "D"], "P": ["R"], "R": ["F"], "F": ["R", "V"]}

const HORIZONTAIS := ["AR", "RP"]
const VERTICAIS := [PORTA, "RF"]
const GRAMOFONE := "B"

var nivel: int
var rotas: Array = ROTAS
var posicoes := POSICOES.duplicate()
var locais := LOCAIS.duplicate()
var patrulha := PATRULHA.duplicate()
var luz := LUZ.duplicate()
var flores := ""
var abre := ""
var fecha := ""
var notas := ""
var duracao_eco := 3
var ponte := false
var porta := PORTA


func _init(indice: int):
	nivel = indice
	match nivel:
		TROCA:
			rotas = ROTAS.duplicate()
			rotas.erase("RP")
			patrulha = {"C": "P", "P": "Q", "Q": "V", "V": "B", "B": "E", "E": "D", "D": "F", "F": "C"}
			for ponto in patrulha:
				if ponto != "C":
					luz[ponto] = [patrulha[ponto]]
		VIGILIA:
			posicoes.A = Vector3(-3.19, 0, 0)
			posicoes.P = Vector3(3.86, 0, 0)
			rotas = ["EB", "ED", "AD", "AR", PORTA, "RF", "RP", "VQ", "QP", "PC", "FC", "CS", "BV", DUTO]
			locais.merge(
				{"A": "Teclas", "B": "Gramofone", "R": "Eixo", "P": "Lótus", "Q": "Camélia", "C": "Teclas"}, true
			)
			patrulha = {
				"F": "C", "C": "P", "P": "Q", "Q": "P", "S": "C", "V": "Q",
				"R": "P", "A": "R", "D": "A", "E": "B", "B": "E"
			}
			for ponto in patrulha:
				luz[ponto] = [patrulha[ponto]]
			ponte = true
			flores = "PQ"
			abre = "BV"
			fecha = "CS"
			notas = "AC"
			duracao_eco = 2
		JARDIM:
			rotas = [
				"EA", "EB", "ED", "AB", "AD", "BV", "AR", "DF", PORTA, "RF", "VQ", "RP", "FC", "QP", "PC", "PS"
			]
			locais.merge(
				{"A": "Estufa", "B": "Camélia", "D": "Hera", "F": "Lótus", "Q": "Laranjal", "R": "Lago"}, true
			)
			flores = "BF"
			abre = "BV"
			fecha = "PS"
		ECOS:
			posicoes.merge(
				{
					"B": Vector3(-4.91, 0, -2.47),
					"D": Vector3(-5.05, 0, 2.39),
					"A": Vector3(-3.19, 0, 0),
					"P": Vector3(3.14, 0, 0),
					"Q": Vector3(4.78, 0, -2.45),
					"C": Vector3(4.87, 0, 2.39)
				},
				true
			)
			rotas = ["EB", "ED", "AB", "AD", "AR", "DF", "VQ", PORTA, "RF", "RP", "FC", "QP", "PC", "CS"]
			locais.merge({"A": "Palco", "B": "Gramofone", "D": "Teclas", "Q": "Teclas", "F": "Plateia"}, true)
			patrulha.merge({"A": "R", "D": "F", "B": "A", "E": "A", "V": "R", "Q": "P", "S": "C"})
			luz.merge({"A": ["R"], "D": ["A"], "B": ["A"], "E": ["B"], "V": ["Q"], "Q": ["P"], "S": ["C"]})
			notas = "DQ"
		ASTROS:
			posicoes.merge(
				{
					"B": Vector3(-4.62, 0, -2.67),
					"D": Vector3(-4.947, 0, 2.47),
					"A": Vector3(-2.88, 0, 0),
					"P": Vector3(2.94, 0, 0),
					"Q": Vector3(5.03, 0, -2.61),
					"C": Vector3(4.827, 0, 2.44)
				},
				true
			)
			rotas = [
				"EB", "EA", "ED", "AB", "AD", "AR", "DF", PORTA, "RF", "RP", "VQ", "QP", "PC", "FC", "PS", "CS"
			]
			locais.merge(
				{"A": "Oeste", "B": "Atlas", "D": "Luneta", "R": "Eixo", "F": "Sul", "Q": "Zênite", "P": "Leste"},
				true
			)
			patrulha = {"R": "A", "A": "D", "D": "F", "F": "C", "C": "S", "S": "P", "P": "R"}
			luz = {}
			for k in patrulha:
				luz[k] = [patrulha[k]]
			luz.A = ["B"]
			luz.D = ["E"]
			ponte = true
		CONTRATEMPO, ECLIPSE:
			posicoes.merge(
				{
					"B": Vector3(-4.55, 0, -2.63),
					"D": Vector3(-4.97, 0, 2.62),
					"A": Vector3(-3.83, 0, 0),
					"P": Vector3(3.52, 0, 0),
					"F": Vector3(0, 0, 3.031),
					"Q": Vector3(4.81, 0, -2.56),
					"C": Vector3(5.17, 0, 2.57)
				},
				true
			)
			rotas = [
				"ED" if nivel == CONTRATEMPO else "EA",
				"EB",
				"AB",
				"AD",
				"AR",
				"DF",
				PORTA,
				"RF",
				"RP",
				"VQ",
				"QP",
				"PC",
				"FC",
				"CS"
			]
			locais.merge(
				{
					"A": "Arco",
					"B": "Gramofone",
					"D": "Teclas",
					"F": "Sul",
					"R": "Eixo",
					"P": "Teclas",
					"Q": "Zênite"
				},
				true
			)
			patrulha = {
				"Q": "P",
				"P": "Q",
				"E": "A",
				"B": "A",
				"D": "F",
				"A": "D",
				"V": "Q",
				"C": "P",
				"R": "P",
				"F": "C",
				"S": "C"
			}
			luz = {
				"Q": ["V"],
				"P": ["C"],
				"C": ["F"],
				"S": ["P"],
				"D": ["A"],
				"A": ["D"],
				"V": ["Q"],
				"F": ["D"],
				"B": ["A"],
				"E": ["A"]
			}
			ponte = true
			notas = "DP"
			duracao_eco = 2
			if nivel == ECLIPSE:
				rotas.append("BV")
				flores = "BA"
				locais.A = "Lótus"
				locais.B = "Camélia"
				abre = "BV"
				fecha = "CS"
	if ponte:
		porta = ""


func piso(posicao: Vector3) -> String:
	var p := Vector2(posicao.x, posicao.z)
	if ponte and p.length_squared() < RAIO_PONTE * RAIO_PONTE:
		return "metal"
	if DUTO in rotas and absf(p.x - posicoes.B.x) < 0.568 and absf(absf(p.y) - 2.625) < 0.568:
		return "metal"
	if nivel == TROCA and PASSADEIRA.has_point(p):
		return "veludo"
	if nivel == ECOS:
		return "madeira"
	if nivel == JARDIM:
		return "lajota"
	return ""


func passagem(trecho: String, flor: bool, turno: int, policial := false) -> bool:
	if trecho == (DUTO if policial else SERVICO) or trecho == (fecha if flor else abre):
		return false
	return not ponte or trecho not in (HORIZONTAIS if turno % 2 else VERTICAIS)


func grafo(policial: bool, flor: bool, turno: int) -> Dictionary:
	var adjacencias := {}
	for ponto in locais:
		adjacencias[ponto] = {}
	for trecho: String in rotas:
		if not passagem(trecho, flor, turno, policial):
			continue
		var a := trecho[0]
		var b := trecho[1]
		var custo := CUSTO_PORTA if policial and trecho == porta else 1
		adjacencias[a][b] = custo
		adjacencias[b][a] = custo
	return adjacencias


static func na_galeria(indice: int) -> bool:
	return indice in [PRIMEIRA, TROCA, VIGILIA]


static func seguinte(indice: int) -> int:
	if indice in [ECLIPSE, VIGILIA]:
		return -1
	return ORDEM[ORDEM.find(indice) + 1]


static func liga(trecho: String, a: String, b: String) -> bool:
	return trecho == a + b or trecho == b + a


static func rumo(de: Vector3, para: Vector3) -> float:
	var delta := para - de
	return atan2(-delta.x, -delta.z)
