class_name Phrases
extends RefCounted
## All sentences. The key is also the name of the voice file. The names of the clothes are in data/clothes/.

const TEXTS: Dictionary[String, String] = {
	"zimmer_begruessung": "Servus! Was machen wir mit Gretchen?",
	"schild_baden": "Baden",
	"schild_anziehen": "Anziehen",
	"schild_album": "Album",
	"bad_blaetter": "Gretchen war im Gatsch! Bürste die Blätter weg!",
	"bad_nass": "Mach Gretchen mit der Brause nass!",
	"bad_shampoo": "Schäum sie mit dem Shampoo ein!",
	"bad_abbrausen": "Brause den Schaum wieder weg!",
	"bad_beuteln": "Achtung, Gretchen beutelt sich!",
	"bad_handtuch": "Rubbel sie mit dem Handtuch ab!",
	"bad_foehn": "Föhn das Fell trocken!",
	"bad_kamm": "So flauschig! Kämm das Fell schön glatt!",
	"bad_schere": "Sie sieht ja nichts! Schneid die langen Haare ab!",
	"bad_leckerli": "Brav, Gretchen! Gib ihr ein Leckerli!",
	"bad_fertig": "Sauber und flauschig! Gretchen ist fertig.",
	"packerl_zu": "Ein Packerl für Gretchen! Mach es auf!",
	"packerl_offen": "Das hängt jetzt in deinem Kasten!",
	"noch_eingepackt": "Noch eingepackt! Bade Gretchen, dann bekommst du ein Packerl.",
	"kasten_begruessung": "Was soll Gretchen anziehen?",
	"kasten_ort": "Wohin geht Gretchen?",
	"foto_gemacht": "Klick! Das Foto ist im Album.",
	"album_offen": "Das sind deine Fotos von Gretchen!",
	"album_leer": "Noch kein Foto da. Zieh Gretchen an und mach eines!",
	"album_kuebel": "Welches Foto soll in den Mistkübel?",
	"album_frage": "Soll dieses Foto wirklich weg?",
	"schild_behalten": "Behalten",
	"schild_wegwerfen": "Wegwerfen",
	"foto_weg": "Schwupp, das Foto ist weg!",
}


static func text(key: String) -> String:
	return TEXTS.get(key, "")
