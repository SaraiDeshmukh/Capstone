"""Records what Flo says in the app, in a young Indian-English voice.

    python3 tool/voice/record.py              lines that have no recording yet
    python3 tool/voice/record.py --all        everything again
    python3 tool/voice/record.py gap same     these lines again

The lines come from the app itself: lib/data/flo_lines.dart and the intros in
lib/features/activity/activity_info.dart. The recordings go to assets/voice and
their list to lib/data/voice_clips.dart. A speech recogniser listens to every
recording, and a line is said in another way until each word is understood.

Needs ffmpeg, `pip install onnxruntime sherpa-onnx numpy scipy soundfile`, and
two folders from https://github.com/k2-fsa/sherpa-onnx/releases, unpacked in
the folder that VOICE_MODELS names:
  kokoro-multi-lang-v1_0       (release tts-models, Apache 2.0)
  sherpa-onnx-whisper-base.en  (release asr-models, MIT)
"""
import os
import re
import shutil
import subprocess
import sys
from fractions import Fraction

import numpy as np
import soundfile
from scipy.signal import resample_poly

APP = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
MODELS = os.environ.get('VOICE_MODELS', os.path.dirname(__file__))
KOKORO = f'{MODELS}/kokoro-multi-lang-v1_0/'
WHISPER = f'{MODELS}/sherpa-onnx-whisper-base.en/'

# Speaker 31 is a Hindi-speaking woman. YOUNG makes her sound that much smaller.
SPEAKER = 31
YOUNG = 1.32

# ── The lines ────────────────────────────────────────────────────────────────

STRING = r"(?:'(?:[^'\\]|\\.)*'|\"(?:[^\"\\]|\\.)*\")"


def lines():
    """{file name: text}, read from the app."""
    text = lambda s: ''.join(
        re.sub(r'\\(.)', r'\1', x[1:-1]) for x in re.findall(STRING, s))
    snake = lambda s: re.sub('([A-Z])', lambda m: '_' + m[1].lower(), s)
    info = open(f'{APP}/lib/features/activity/activity_info.dart').read()
    flo = open(f'{APP}/lib/data/flo_lines.dart').read()
    found = {}
    for m in re.finditer(
            rf"picture: 'act_(\w+)'.*?intro:\s*({STRING}(?:\s*{STRING})*),",
            info, re.S):
        if m[1] != 'wotd':  # that page has no introduction
            found['intro_' + m[1]] = text(m[2])
    for m in re.finditer(
            rf'static const (\w+) =\s*({STRING}(?:\s*{STRING})*);', flo):
        found[snake(m[1])] = text(m[2])
    return found


def write_list(found):
    quote = lambda s: f'"{s}"' if "'" in s else f"'{s}'"
    with open(f'{APP}/lib/data/voice_clips.dart', 'w') as f:
        f.write('// Made by tool/voice/record.py. Do not edit by hand.\n\n'
                '/// The recordings in assets/voice, by the exact text that is '
                'said.\nconst kVoiceClips = <String, String>{\n')
        for name, line in found.items():
            f.write(f"  {quote(line)}: '{name}',\n")
        f.write('};\n')


# ── How words sound in Indian English ────────────────────────────────────────

# Words that the rules below get wrong.
OWN = {
    'a': 'ə', 'the': 'də', 'thee': 'diː', 'to': 'ʈʊ', 'too': 'ʈˈuː',
    'of': 'ɔʋ', 'on': 'ɔn', 'one': 'wˈʌn', 'ones': 'wˈʌnz', 'what': 'wˈɔʈ',
    'wrong': 'ɾˈɔŋ', 'for': 'fɔːɾ', 'or': 'ɔːɾ', 'your': 'jɔːɾ', 'you': 'juː',
    'me': 'miː', 'my': 'maːɪ', 'i': 'ˈaːɪ', "i'm": 'ˈaːɪm', 'are': 'aːɾ',
    'and': 'ænɖ', 'can': 'kæn', 'with': 'wɪd', 'will': 'wɪl', 'which': 'wˈɪc',
    'word': 'wˈɜːɾɖ', 'words': 'wˈɜːɾɖz', 'first': 'fˈɜːɾsʈ',
    'activities': 'ækʈˈɪʋɪʈiz', 'opposite': 'ˈɔpəzɪʈ',
    'opposites': 'ˈɔpəzɪʈs', 'question': 'kwˈɛscən', 'questions': 'kwˈɛscənz',
    'sentence': 'sˈɛnʈɛns', 'sentences': 'sˈɛnʈɛnsɪz', 'oops': 'ˈuːps',
    'superstar': 'sˈuːpəɾsʈˌaːɾ', 'okay': 'ˌoːkˈA', 'say': 'sˈA',
    'day': 'ɖˈA', 'away': 'əwˈA', 'they': 'dA', 'every': 'ˈɛʋɾi',
    'order': 'ˈɔːɾɖəɾ', 'listen': 'lˈɪsən', 'listening': 'lˈɪsənɪŋ',
    'false': 'fˈɔːls', 'all': 'ˈɔːl', 'hero': 'hˈiːɾoː', 'ears': 'ˈiːɾz',
    'new': 'njˈuː', 'assessment': 'əsˈɛsmənʈ', 'little': 'lˈɪʈəl',
    'tongue': 'ʈˈʌŋ', 'uh': 'ˈʌ', 'detective': 'ɖɪʈˈɛkʈɪʋ', 'up': 'ʌp',
    'some': 'sˈʌm', 'them': 'ðɛm', 'then': 'dˈɛn', 'this': 'dɪs',
    'these': 'diːz', 'that': 'dæʈ', 'not': 'nˈɔʈ', 'put': 'pˈʊʈ',
    'go': 'ɡˈoː', 'how': 'hˈaːʊ', 'should': 'ʃʊɖ', 'shaken': 'ʃˈeːkən',
}
_american = {}


def _say_word(word):
    if word in OWN:
        return OWN[word]
    if not _american:
        for row in open(KOKORO + 'lexicon-us-en.txt', encoding='utf8'):
            parts = row.split()
            _american.setdefault(parts[0], ''.join(parts[1:]))
    s = _american[word]
    for a, b in (('ɾ', 'ʈ'), ('ᵊ', 'ə'), ('ᵻ', 'ɪ'), ('ɑɹ', 'aːɹ'),
                 ('ɔɹ', 'ɔːɹ'), ('ɜɹ', 'ʌɹ'), ('ɑ', 'ɔ'), ('t', 'ʈ'),
                 ('d', 'ɖ'), ('θ', 'tʰ'), ('ð', 'd'), ('v', 'ʋ'), ('ʧ', 'c'),
                 ('ʤ', 'ɟ'), ('A', 'eː'), ('O', 'oː'), ('I', 'aːɪ'),
                 ('W', 'aːʊ'), ('Y', 'ɔːɪ'), ('ɹ', 'ɾ')):
        s = s.replace(a, b)
    s = re.sub('i(?!ː)(?=.)', 'iː', s)
    if s.count('ˈ') == 1 and re.search('ˈ[^aeiouəɛɪʊʌɔæ]*i$', s):
        s += 'ː'
    return re.sub('u(?!ː)', 'uː', s)


def sounds(line, style):
    """[style] is how strong the t and d are: 0 light, 1 soft, 2 strong."""
    out = []
    for m in re.finditer(r"[A-Za-z']+|[.,!?:]|\s+|-", line):
        part = m[0].lower()
        if not re.match("[a-z']", part):
            out.append(' ' if part.isspace() or part == '-' else part)
            continue
        if part == 'the' and re.match(r'\s+[aeio]', line[m.end():]):
            part = 'thee'
        s = _say_word(part)
        if style == 0:
            s = s.replace('ʈ', 't').replace('ɖ', 'd')
        elif style == 1:
            s = re.sub('^(ˈ?)ʈ(?=[^ɾs])', r'\1ʈʰ', s)
        out.append(s)
    return re.sub(' +', ' ', ''.join(out)).strip()


# ── Speaking and listening ───────────────────────────────────────────────────

_kept = {}


def speak(phonemes, slow, speaker=SPEAKER, young=YOUNG):
    if 'voice' not in _kept:
        import onnxruntime
        _kept['voice'] = onnxruntime.InferenceSession(
            KOKORO + 'model.onnx', providers=['CPUExecutionProvider'])
        _kept['styles'] = np.fromfile(
            KOKORO + 'voices.bin', np.float32).reshape(-1, 510, 1, 256)
        rows = open(KOKORO + 'tokens.txt', encoding='utf8').read().split('\n')
        _kept['ids'] = {r.rsplit(' ', 1)[0] or ' ': int(r.rsplit(' ', 1)[1])
                        for r in rows if r}
    ids = [_kept['ids'][c] for c in phonemes]
    sound = _kept['voice'].run(None, {
        'tokens': np.array([[0, *ids, 0]], np.int64),
        'style': _kept['styles'][speaker][len(ids)],
        'speed': np.array([1 / (young * slow)], np.float32),
    })[0].reshape(-1)
    size = Fraction(1 / young).limit_denominator(200)
    sound = resample_poly(sound, size.numerator, size.denominator)
    # Cut the silence and soften both ends.
    loud = np.convolve(np.abs(sound), np.ones(480) / 480, 'same')
    loud = np.where(loud > .012 * np.abs(sound).max())[0]
    sound = sound[max(0, loud[0] - 960):loud[-1] + 2900].copy()
    sound[:290] *= np.linspace(0, 1, 290)
    sound[-1440:] *= np.linspace(1, 0, 1440)
    return (sound / np.abs(sound).max() * .89).astype(np.float32)


def understood(sound):
    if 'ears' not in _kept:
        import sherpa_onnx
        _kept['ears'] = sherpa_onnx.OfflineRecognizer.from_whisper(
            encoder=WHISPER + 'base.en-encoder.int8.onnx',
            decoder=WHISPER + 'base.en-decoder.int8.onnx',
            tokens=WHISPER + 'base.en-tokens.txt')
    quiet = np.zeros(5000, np.float32)
    stream = _kept['ears'].create_stream()
    stream.accept_waveform(16000, np.concatenate(
        [quiet, resample_poly(sound, 2, 3).astype(np.float32), quiet]))
    _kept['ears'].decode_stream(stream)
    return stream.result.text.strip()


def mistakes(line, heard):
    """The share of the words that were heard wrong."""
    def words(s):
        s = re.sub('[^a-z0-9 ]', '', s.lower().replace('-', ' '))
        for a, b in (('10', 'ten'), ('okay', 'ok'), ('flow', 'flo'),
                     ('uhoh', 'uh oh')):
            s = s.replace(a, b)
        return s.split()
    a, b = words(line), words(heard)
    row = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        last, row[0] = row[0], i
        for j, y in enumerate(b, 1):
            last, row[j] = row[j], min(row[j] + 1, row[j - 1] + 1,
                                       last + (x != y))
    return row[-1] / len(a)


def save(sound, path):
    soundfile.write('/tmp/flo.wav', sound, 24000)
    subprocess.run(
        ['ffmpeg', '-y', '-loglevel', 'error', '-i', '/tmp/flo.wav', '-af',
         'highpass=f=90,loudnorm=I=-17:TP=-1.5:LRA=7', '-ar', '24000', '-ac',
         '1', '-b:a', '48k', path], check=True)


def played(path):
    """The sound of a saved recording, which is what children hear."""
    raw = subprocess.run(
        ['ffmpeg', '-loglevel', 'error', '-i', path, '-f', 'f32le', '-ac', '1',
         '-ar', '24000', '-'], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32)


def record(line, path):
    """Tries takes that differ a little, too little to sound like another
    voice, until every word is understood."""
    best = None
    for young in (YOUNG, YOUNG - .02, YOUNG + .02, YOUNG - .06):
        for slow in (1.06, 1.14, .99, 1.22, 1.3):
            for style in (1, 2, 0):
                sound = speak(sounds(line, style), slow, young=young)
                save(sound, '/tmp/flo.mp3')
                heard = understood(played('/tmp/flo.mp3'))
                wrong = mistakes(line, heard)
                if best is None or wrong < best[0]:
                    shutil.copy('/tmp/flo.mp3', path)
                    best = wrong, heard
                if wrong == 0:
                    return best
    return best


if __name__ == '__main__':
    found = lines()
    folder = f'{APP}/assets/voice'
    os.makedirs(folder, exist_ok=True)
    for old in os.listdir(folder):
        if old.endswith('.mp3') and old[:-4] not in found:
            os.remove(f'{folder}/{old}')
    asked = sys.argv[1:]
    for name, line in found.items():
        path = f'{folder}/{name}.mp3'
        if '--all' in asked or name in asked or (
                not asked and not os.path.exists(path)):
            wrong, heard = record(line, path)
            print(f'{name:16s}', 'clear' if wrong == 0 else
                  f'{wrong:.0%} unclear, heard: {heard}', flush=True)
    write_list(found)
