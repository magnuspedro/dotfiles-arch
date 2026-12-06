# Gera widgets/tasks.svg: um ponto embaixo do ícone para apps abertos (estilo Mac), sem a linha.
# Rode de novo após mudar algo aqui:  python3 make-tasks-svg.py > widgets/tasks.svg
# Só a peça "bottom" de cada frame tem desenho; ela é esticada (hint-stretch-borders) e tem a largura
# nativa de um ícone da dock (W), então o ponto fica redondo e no meio.
W = 46          # largura da peça de baixo, ~largura do botão na dock de 44 px menos os cantos
C = 2           # cantos/bordas de cima e dos lados
B = 7           # altura da borda de baixo (onde fica o ponto)
R = 2           # raio do ponto
dots = {        # estado: (cor, opacidade) — paleta Gruvbox
    "normal":    ("#ebdbb2", 0.55),
    "focus":     ("#ebdbb2", 1.0),
    "minimized": ("#a89984", 0.45),
    "attention": ("#fe8019", 1.0),
}
locs = ["", "south-"]   # dock embaixo
H = C + 2 + B
frames = []   # cada frame numa faixa própria do SVG: o KSvg desenha tudo que cai na caixa do elemento
out = ['SVG_HEADER',
       '  <rect id="hint-stretch-borders" x="0" y="0" width="1" height="1" fill-opacity="0"/>']
def frame(prefix, dot):
    oy = len(frames) * (H + 2); frames.append(prefix)
    xs = {"left": (0, C), "": (C, W), "right": (C + W, C)}
    ys = {"top": (oy, C), "": (oy + C, 2), "bottom": (oy + C + 2, B)}
    for yn, (y, h) in ys.items():
        for xn, (x, w) in xs.items():
            name = (yn + xn) or "center"
            rect = f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill-opacity="0"/>'
            if name == "bottom" and dot:
                # o KSvg desenha só o nó com o id: o ponto precisa estar dentro do grupo
                color, op = dot
                circle = f'<circle cx="{x + w/2}" cy="{y + h/2}" r="{R}" fill="{color}" fill-opacity="{op}"/>'
                out.append(f'  <g id="{prefix}-{name}">{rect}{circle}</g>')
            else:
                out.append(f'  <rect id="{prefix}-{name}" x="{x}" y="{y}" width="{w}" height="{h}" fill-opacity="0"/>')
for l in locs:
    for s, dot in dots.items():
        frame(l + s, dot)
        frame(l + s + "-hover", dot)
    frame(l + "hover", None)
    frame(l + "launcher-hover", None)
out[0] = f'<svg xmlns="http://www.w3.org/2000/svg" width="{C*2+W}" height="{len(frames)*(H+2)}">'
out.append('</svg>')
print("\n".join(out))
