"""Fabrique le paquet CurseForge de Polypode : un seul ZIP avec tous les modules, et l'envoie.

Sur CurseForge, Polypode a une seule page (un seul projet) : le fichier envoyé contient tous les
dossiers d'addon côte à côte (Polypode, Polypode_Data, Polypode_Histoire, Polypode_Histoire_Archive,
Polypode_Map...). Chaque module garde son dépôt git et ses versions : le paquet prend, pour chacun,
la **dernière version publiée sur GitHub** (étiquette v<version>), jamais les fichiers du disque ni
un travail non publié. Publier donc d'abord les modules modifiés avec publier_version.py.

    python tools/publier_paquet.py                    # ZIP + notes (français, et anglais à traduire), dossier temporaire
    python tools/publier_paquet.py --envoyer --essai  # vérifie la clé, le projet, les versions du jeu, sans rien envoyer
    python tools/publier_paquet.py --envoyer          # envoie le ZIP et les notes anglaises traduites, puis note le paquet
    python tools/publier_paquet.py --noter            # paquet envoyé à la main sur CurseForge : le noter
    python tools/publier_paquet.py --map [...]        # mêmes étapes pour la page Polypode Map Standalone

--map : page CurseForge à part, « Polypode Map Standalone » (projet MAP_PROJECT_ID) : ZIP de
Polypode Map seul, à sa dernière version publiée sur GitHub, notes reprises du README depuis la
dernière version envoyée, notée dans MAP_MANIFEST (Publication/Curse/map/envoi.json, historique
des envois). Même clé d'API, mêmes versions du jeu.

--envoyer et --noter reprennent le paquet déjà fabriqué (ZIP, notes et versions des modules du
fichier Polypode-<version>.json écrit à côté) : ils ne refont rien, la traduction des notes
anglaises est donc gardée. L'envoi refuse des notes encore marquées TO_TRANSLATE.

Envoi (API d'envoi de CurseForge, https://support.curseforge.com/support/solutions/articles/9000197321) :
clé d'API créée sur le compte d'auteur CurseForge, rangée hors des dépôts dans le fichier
CONFIG_PATH (JSON : {"token": "...", "project_id": 123456}) ; la variable d'environnement
CURSEFORGE_TOKEN remplace la clé du fichier. Versions du jeu cochées : celles de GAME_VERSIONS,
nommées exactement (version en ligne de Retail et de WoW Forever, jamais celle du serveur de
test : CurseForge propose déjà la suivante) ; à mettre à jour à chaque patch en ligne.

Version du paquet : la date du jour (2026.11.07 ; 2026.11.07.2 pour un deuxième paquet le même
jour), nom affiché « Polypode <version> ». Le dernier paquet envoyé est noté dans
Publication/Curse/paquet.json (version et version de chaque module) : les notes de version du
paquet suivant reprennent les nouveautés de chaque module depuis ce paquet.
"""
import argparse
import datetime
import json
import os
import sys
import tempfile
import urllib.error
import urllib.request
import uuid
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from publier_version import add_module, changes, git, last_release, toc_fields, version_tuple  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))  # ADDONS_POLYPODE
MODULES = ['Polypode', 'Polypode_Data', 'Polypode_Histoire', 'Polypode_Map', 'Polypode_Photo',
           'Polypode_Profil', 'Polypode_Quetes', 'Polypode_Suivi', 'Polypode_Teleport']
MANIFEST = os.path.join(ROOT, 'Publication', 'Curse', 'paquet.json')
# Seuls fichiers livrés sur CurseForge : ceux que le jeu lit (code, images, sons, polices) et la
# documentation. Tout le reste (programmes comme tools/import_bnet.py, données de travail...) est
# écarté et listé : il reste disponible dans les publications GitHub de chaque module.
ALLOWED_EXT = {'.lua', '.toc', '.xml', '.blp', '.tga', '.png', '.jpg', '.ogg', '.mp3', '.ttf', '.otf',
               '.md', '.txt'}
# Dossiers écartés du paquet seulement (gardés dans la publication GitHub) : tools/ de Polypode,
# programme import_bnet.py (hors jeu) et sa notice ; la page CurseForge renvoie à GitHub.
PACK_EXCLUDE_DIRS = {'Polypode': {'tools/'}}

# Envoi sur CurseForge.
API_ROOT = 'https://wow.curseforge.com/api'
CONFIG_PATH = os.path.join(os.path.expanduser('~'), '.polypode', 'curseforge.json')
GAME_VERSIONS = [('Retail', '12.1.7'), ('WoW Forever', '1.60.1')]
# Page Polypode Map Standalone (--map) : identifiant public du projet (« About » de la page).
MAP_PROJECT_ID = 1835490
MAP_MANIFEST = os.path.join(ROOT, 'Publication', 'Curse', 'map', 'envoi.json')


def read_manifest():
    try:
        with open(MANIFEST, encoding='utf-8') as f:
            return json.load(f)
    except FileNotFoundError:
        return None


def pack_version(previous):
    """Date du jour, suffixée .2, .3... si un paquet a déjà été noté aujourd'hui."""
    today = datetime.date.today().strftime('%Y.%m.%d')
    if not previous or not previous['version'].startswith(today):
        return today
    rest = previous['version'][len(today):]
    return f'{today}.{int(rest[1:]) + 1 if rest else 2}'


def paths(folder, version):
    base = os.path.join(folder, f'Polypode-{version}')
    return {'zip': base + '.zip', 'notes': base + '.notes.md', 'notes_en': base + '.notes.en.md',
            'info': base + '.json'}


def build(args, previous, version, files):
    old_versions = previous['modules'] if previous else {}
    modules = {}  # nom -> (dépôt, étiquette)
    for name in MODULES:
        repo = os.path.join(ROOT, name)
        git(repo, 'fetch', '--quiet', '--tags')
        tag = last_release(repo)
        if not tag:
            sys.exit(f'{name} : aucune version publiée sur GitHub : lancer publier_version.py d\'abord.')
        local = toc_fields(repo, name)['Version']
        if version_tuple(local) > version_tuple(tag[1:]):
            print(f'Attention : {name} {local} n\'est pas publié sur GitHub : le paquet prend {tag}.')
        modules[name] = (repo, tag)

    current = {name: tag[1:] for name, (_, tag) in modules.items()}
    if current == old_versions:
        print(f'Attention : aucun module n\'a changé depuis le paquet {previous["version"]}.')

    folders = []
    skipped = []
    count = 0
    with zipfile.ZipFile(files['zip'], 'w', zipfile.ZIP_DEFLATED) as z:
        for name, (repo, tag) in modules.items():
            kept, nested = add_module(z, repo, name, tag, ALLOWED_EXT, skipped,
                                       PACK_EXCLUDE_DIRS.get(name, ()))
            folders += [name, *nested]
            count += len(kept)
    print(f'{os.path.basename(files["zip"])} : {count} fichiers, dossiers {", ".join(folders)}')
    if skipped:
        print(f'Écartés (hors liste des extensions livrées) : {", ".join(skipped)}')

    # Notes de version : en français (référence, pour soi) et en anglais (changelog du fichier sur
    # CurseForge, Markdown). Les lignes de version viennent des README français : dans les notes
    # anglaises, elles restent à traduire avant l'envoi (repère TO_TRANSLATE).
    to_translate = False
    for lang in ('fr', 'en'):
        en = lang == 'en'
        lines = [f'**Polypode {version}**', '', '| Module | Version |', '| --- | --- |']
        for name, (repo, tag) in modules.items():
            fields = toc_fields(repo, name, tag)
            title = (fields.get('Title-enUS') if en else None) or fields.get('Title', name)
            mark = (' (new)' if en else ' (nouveau)') if previous and old_versions.get(name) != tag[1:] else ''
            lines.append(f'| {title} | {tag[1:]}{mark} |')
        for name, (repo, tag) in modules.items():
            since = old_versions.get(name)
            if not previous or since == tag[1:]:  # premier paquet : le tableau suffit
                continue
            news = changes(repo, since, tag)
            if news:
                fields = toc_fields(repo, name, tag)
                title = (fields.get('Title-enUS') if en else None) or fields.get('Title', name)
                if en:
                    head = f'**{title}** ({f"since {since}" if since else "new module"}):'
                    news = [f'{line} TO_TRANSLATE' for line in news]
                    to_translate = True
                else:
                    head = f'**{title}** ({f"depuis {since}" if since else "nouveau module"}) :'
                lines += ['', head, *news]
        lines += ['', '*Full version history (in French) in each module\'s README on GitHub.*' if en
                  else '*Historique complet des versions dans le README de chaque module, sur GitHub.*']
        with open(files['notes_en' if en else 'notes'], 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    with open(files['info'], 'w', encoding='utf-8') as f:
        json.dump({'version': version, 'modules': current}, f, ensure_ascii=False, indent=2)
    print(f'ZIP : {files["zip"]}\nNotes : {files["notes"]}\nNotes CurseForge (anglais) : {files["notes_en"]}')
    if to_translate:
        print('À faire avant l\'envoi : traduire en anglais les lignes marquées TO_TRANSLATE des notes anglaises.')
    print('Puis : --envoyer (envoi par l\'API, puis noté), ou envoi à la main suivi de --noter.')


def map_build(args):
    """ZIP de Polypode Map seul (dernière version publiée) et notes anglaises à traduire."""
    repo = os.path.join(ROOT, 'Polypode_Map')
    git(repo, 'fetch', '--quiet', '--tags')
    tag = last_release(repo)
    if not tag:
        sys.exit('Polypode_Map : aucune version publiée sur GitHub : lancer publier_version.py d\'abord.')
    version = tag[1:]
    local = toc_fields(repo, 'Polypode_Map')['Version']
    if version_tuple(local) > version_tuple(version):
        print(f'Attention : Polypode_Map {local} n\'est pas publié sur GitHub : la page prend {tag}.')
    sent = read_map_manifest()
    since = sent[-1]['version'] if sent else None
    if since == version:
        print(f'Attention : Polypode Map {version} est déjà envoyé sur la page Standalone.')
    files = map_paths(args.dossier, version)
    skipped = []
    with zipfile.ZipFile(files['zip'], 'w', zipfile.ZIP_DEFLATED) as z:
        kept, _ = add_module(z, repo, 'Polypode_Map', tag, ALLOWED_EXT, skipped)
    print(f'{os.path.basename(files["zip"])} : {len(kept)} fichiers, dossier Polypode_Map')
    if skipped:
        print(f'Écartés (hors liste des extensions livrées) : {", ".join(skipped)}')
    news = changes(repo, since, tag)
    lines = [f'**Polypode Map {version}**' + (f' (since {since})' if since else ''), '',
             *[f'{line} TO_TRANSLATE' for line in news], '',
             '*Full version history (in French) in the README on GitHub.*']
    with open(files['notes_en'], 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines) + '\n')
    with open(files['info'], 'w', encoding='utf-8') as f:
        json.dump({'version': version}, f)
    print(f'ZIP : {files["zip"]}\nNotes CurseForge (anglais) : {files["notes_en"]}')
    if news:
        print('À faire avant l\'envoi : traduire en anglais les lignes marquées TO_TRANSLATE des notes anglaises.')
    print('Puis : --map --envoyer (envoi par l\'API, puis noté), ou envoi à la main suivi de --map --noter.')


def read_map_manifest():
    try:
        with open(MAP_MANIFEST, encoding='utf-8') as f:
            return json.load(f)['envois']
    except FileNotFoundError:
        return []


def map_paths(folder, version):
    base = os.path.join(folder, f'Polypode_Map-{version}')
    return {'zip': base + '.zip', 'notes_en': base + '.notes.en.md', 'info': base + '.curse.json'}


def map_built(args):
    """Version de Polypode Map déjà fabriquée (dernière publiée sur GitHub) et ses fichiers."""
    tag = last_release(os.path.join(ROOT, 'Polypode_Map'))
    version = tag[1:] if tag else None
    files = map_paths(args.dossier, version)
    if not version or not os.path.exists(files['info']):
        sys.exit('Pas de ZIP de Polypode Map fabriqué : lancer publier_paquet.py --map d\'abord.')
    return version, files


def map_note(version):
    sent = read_map_manifest()
    sent.append({'version': version, 'date': datetime.date.today().isoformat()})
    with open(MAP_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'envois': sent}, f, ensure_ascii=False, indent=2)
        f.write('\n')
    print(f'Noté : Polypode Map {version} dans {MAP_MANIFEST} (à committer dans C:\\PROJETS).')


def built_info(files, version):
    """Paquet déjà fabriqué pour cette version : versions des modules (fichier .json)."""
    try:
        with open(files['info'], encoding='utf-8') as f:
            info = json.load(f)
    except FileNotFoundError:
        sys.exit(f'Pas de paquet {version} fabriqué ({files["info"]}) : lancer publier_paquet.py d\'abord.')
    return info


def note(version, modules):
    with open(MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'version': version, 'date': datetime.date.today().isoformat(), 'modules': modules},
                  f, ensure_ascii=False, indent=2)
        f.write('\n')
    print(f'Noté : paquet {version} dans {MANIFEST} (à committer dans C:\\PROJETS).')


def read_config(map_page=False):
    config = {}
    if os.path.exists(CONFIG_PATH):
        with open(CONFIG_PATH, encoding='utf-8') as f:
            config = json.load(f)
    token = os.environ.get('CURSEFORGE_TOKEN') or config.get('token')
    project = (config.get('map_project_id') or MAP_PROJECT_ID) if map_page else config.get('project_id')
    if not token or not project:
        sys.exit(f'Clé d\'API ou identifiant du projet manquant : remplir {CONFIG_PATH} '
                 '(JSON : {"token": "...", "project_id": 123456}).')
    return token, int(project)


def api(path, token, data=None, content_type=None):
    request = urllib.request.Request(API_ROOT + path, data=data, headers={'X-Api-Token': token})
    if content_type:
        request.add_header('Content-Type', content_type)
    try:
        with urllib.request.urlopen(request, timeout=120) as response:
            return json.loads(response.read().decode('utf-8'))
    except urllib.error.HTTPError as e:
        body = e.read().decode('utf-8', 'replace')[:500]
        sys.exit(f'CurseForge a refusé la demande {path} : {e.code} {e.reason} {body}')


def pick_game_versions(versions):
    """Identifiants CurseForge des versions de GAME_VERSIONS : [(libellé, id)]."""
    chosen = []
    for label, name in GAME_VERSIONS:
        ids = [v['id'] for v in versions if v.get('name') == name]
        if len(ids) != 1:
            sys.exit(f'Version du jeu {label} {name} : {len(ids)} trouvée(s) chez CurseForge au lieu '
                     'd\'une : vérifier GAME_VERSIONS.')
        chosen.append((f'{label} {name}', ids[0]))
    return chosen


def multipart(fields, file_field, file_path):
    boundary = uuid.uuid4().hex
    parts = []
    for key, value in fields.items():
        parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{key}"\r\n\r\n'
                     .encode('utf-8') + value.encode('utf-8') + b'\r\n')
    with open(file_path, 'rb') as f:
        content = f.read()
    parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{file_field}"; '
                 f'filename="{os.path.basename(file_path)}"\r\nContent-Type: application/zip\r\n\r\n'
                 .encode('utf-8') + content + b'\r\n')
    parts.append(f'--{boundary}--\r\n'.encode('utf-8'))
    return b''.join(parts), f'multipart/form-data; boundary={boundary}'


def upload(args, files, display_name, map_page=False):
    """Envoie files['zip'] avec les notes anglaises files['notes_en'] ; rend vrai si envoyé."""
    with open(files['notes_en'], encoding='utf-8') as f:
        changelog = f.read()
    if 'TO_TRANSLATE' in changelog:
        sys.exit(f'Notes anglaises pas encore traduites (TO_TRANSLATE) : {files["notes_en"]}')
    token, project = read_config(map_page)
    game_versions = pick_game_versions(api('/game/versions', token))
    metadata = {'changelog': changelog, 'changelogType': 'markdown', 'displayName': display_name,
                'gameVersions': [vid for _, vid in game_versions], 'releaseType': 'release'}
    print(f'Projet {project}, fichier {os.path.basename(files["zip"])}, nom « {display_name} », '
          f'versions du jeu : {", ".join(f"{n} ({vid})" for n, vid in game_versions)}.')
    if args.essai:
        print('Essai : rien n\'est envoyé.')
        return False
    body, content_type = multipart({'metadata': json.dumps(metadata)}, 'file', files['zip'])
    result = api(f'/projects/{project}/upload-file', token, body, content_type)
    print(f'Envoyé sur CurseForge : fichier n° {result.get("id")} (en attente de validation par CurseForge).')
    return True


def send(args, version, files):
    info = built_info(files, version)
    if upload(args, files, f'Polypode {version}'):
        note(version, info['modules'])


def main():
    parser = argparse.ArgumentParser(description='Fabrique le ZIP CurseForge de Polypode (tous les modules).')
    parser.add_argument('--dossier', default=tempfile.gettempdir(), help='où écrire le ZIP et les notes')
    parser.add_argument('--envoyer', action='store_true',
                        help='envoyer le paquet déjà fabriqué sur CurseForge (API), puis le noter')
    parser.add_argument('--essai', action='store_true', help='avec --envoyer : tout vérifier sans envoyer')
    parser.add_argument('--noter', action='store_true',
                        help='noter le paquet déjà fabriqué comme envoyé sur CurseForge (paquet.json)')
    parser.add_argument('--map', action='store_true',
                        help='page Polypode Map Standalone : Polypode Map seul (mêmes options)')
    args = parser.parse_args()

    if args.map:
        if args.envoyer or args.noter:
            version, files = map_built(args)
            if args.noter or upload(args, files, f'Polypode Map {version}', map_page=True):
                map_note(version)
        else:
            map_build(args)
        return

    previous = read_manifest()
    version = pack_version(previous)
    files = paths(args.dossier, version)
    if args.envoyer:
        send(args, version, files)
    elif args.noter:
        note(version, built_info(files, version)['modules'])
    else:
        build(args, previous, version, files)


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    main()
