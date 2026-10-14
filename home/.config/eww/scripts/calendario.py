#!/usr/bin/env python3
"""Mês do calendário para o painel do relógio (eww), em JSON.

    calendario.py <deslocamento-de-meses> [AAAA-MM-DD selecionado]

Os eventos vêm do khal (calendários sincronizados pelo vdirsyncer — ver
~/.config/hypr/scripts/calendarios.sh). Sem khal, o calendário sai sem eventos.
"""
import calendar
import datetime as dt
import json
import os
import shutil
import subprocess
import sys
import textwrap

MESES = ["Janeiro", "Fevereiro", "Março", "Abril", "Maio", "Junho", "Julho",
         "Agosto", "Setembro", "Outubro", "Novembro", "Dezembro"]
MESES_CURTOS = ["JAN", "FEV", "MAR", "ABR", "MAI", "JUN", "JUL", "AGO", "SET",
                "OUT", "NOV", "DEZ"]


def eventos(inicio: dt.date, fim: dt.date) -> dict:
    """{'AAAA-MM-DD': [{'hora': 'HH:MM', 'titulo': ...}]} do intervalo, via khal."""
    if not shutil.which("khal"):
        return {}
    formato = "{start-date}\t{start-time}\t{end-date}\t{title}\t{calendar}"
    try:
        saida = subprocess.run(
            ["khal", "list", "--day-format", "", "--format", formato,
             inicio.isoformat(), fim.isoformat()],
            capture_output=True, text=True, timeout=10).stdout
    except (subprocess.SubprocessError, OSError):
        return {}
    por_dia: dict = {}
    for linha in saida.splitlines():
        partes = linha.split("\t")
        if len(partes) < 4:
            continue
        ini, hora, fim_ev, titulo = partes[:4]
        calendario_nome = partes[4] if len(partes) > 4 else ""
        try:
            d0 = dt.date.fromisoformat(ini)
            d1 = dt.date.fromisoformat(fim_ev) if fim_ev else d0
        except ValueError:
            continue
        # eventos de vários dias aparecem em cada dia do intervalo visível
        dia = max(d0, inicio)
        while dia <= min(d1, fim):
            if dia < d1 or dia == d0 or hora:
                por_dia.setdefault(dia.isoformat(), []).append({
                    "hora": hora if (hora and dia == d0) else "DIA",
                    # já quebrado (~28 caracteres): ver o comentário em notificacoes.sh
                    "titulo": "\n".join(textwrap.wrap(titulo.strip(), 28)) or titulo,
                    "calendario": calendario_nome,
                })
            dia += dt.timedelta(days=1)
    for lista in por_dia.values():
        lista.sort(key=lambda e: (e["hora"] != "DIA", e["hora"]))
    return por_dia


def eventos_em_cache(inicio: dt.date, fim: dt.date) -> dict:
    """Eventos do mês visível, guardados enquanto o painel está aberto.

    O khal leva ~0,3 s; com o cache, clicar num dia é instantâneo. O agenda.sh
    apaga o cache ao abrir o painel e o calendarios.sh, depois de sincronizar.
    """
    pasta = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "af-agenda")
    arquivo = os.path.join(pasta, f"eventos-{inicio}-{fim}.json")
    try:
        with open(arquivo, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        pass
    ev = eventos(inicio, fim)
    try:
        os.makedirs(pasta, exist_ok=True)
        with open(arquivo, "w", encoding="utf-8") as f:
            json.dump(ev, f, ensure_ascii=False)
    except OSError:
        pass
    return ev


def main() -> None:
    desloc = int(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1] else 0
    hoje = dt.date.today()
    ano, mes = divmod(hoje.month - 1 + desloc, 12)
    ano += hoje.year
    mes += 1
    try:
        sel = dt.date.fromisoformat(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2] else hoje
    except ValueError:
        sel = hoje

    # semanas começando na segunda, completas com os dias dos meses vizinhos
    semanas = calendar.Calendar(firstweekday=0).monthdatescalendar(ano, mes)
    ev = eventos_em_cache(semanas[0][0], semanas[-1][-1])
    linhas = [[{
        "data": d.isoformat(),
        "n": d.day,
        "fora": d.month != mes,
        "hoje": d == hoje,
        "sel": d == sel,
        "evento": d.isoformat() in ev,
    } for d in semana] for semana in semanas]

    eventos_sel = ev.get(sel.isoformat(), [])
    if not eventos_sel and sel.isoformat() not in ev:
        # dia selecionado fora da grade visível
        eventos_sel = eventos(sel, sel).get(sel.isoformat(), [])
    rotulo = f"{sel.day:02d} {MESES_CURTOS[sel.month - 1]}"
    print(json.dumps({
        "titulo": f"{MESES[mes - 1]} {ano}",
        "desloc": desloc,
        "linhas": linhas,
        "sel": sel.isoformat(),
        "sel_rotulo": ("HOJE / " if sel == hoje else "") + rotulo,
        "eventos": eventos_sel,
        "tem_khal": bool(shutil.which("khal")),
    }, ensure_ascii=False))


if __name__ == "__main__":
    main()
