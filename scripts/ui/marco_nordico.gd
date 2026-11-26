extends RefCounted

## Copias locales a escala de UI: las esquinas mantienen proporción al ampliar el centro.
static func crear(textura: Texture2D, ancho: int, corte: Vector2, margen: Vector2) -> StyleBoxTexture:
	var imagen: Image = textura.get_image()
	if imagen.is_compressed():
		imagen.decompress()
	var alto: int = roundi(imagen.get_height() * float(ancho) / imagen.get_width())
	imagen.resize(ancho, alto, Image.INTERPOLATE_NEAREST)
	var estilo := StyleBoxTexture.new()
	estilo.texture = ImageTexture.create_from_image(imagen)
	for lado in [SIDE_LEFT, SIDE_RIGHT]:
		estilo.set_texture_margin(lado, corte.x)
		estilo.set_content_margin(lado, margen.x)
	for lado in [SIDE_TOP, SIDE_BOTTOM]:
		estilo.set_texture_margin(lado, corte.y)
		estilo.set_content_margin(lado, margen.y)
	return estilo
