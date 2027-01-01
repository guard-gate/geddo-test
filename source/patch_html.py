import re
html = open('build/index.html', encoding='utf-8').read()
if 'Geddo loader' in html:
    print('already patched'); raise SystemExit
loader = open('loader_snippet.html', encoding='utf-8').read()
counter = '<script>(function(){try{var s=document.createElement("script");s.src="https://guard-gate.github.io/counter.js?g=geddo";s.async=true;document.head.appendChild(s);}catch(e){}})();</script>\n'
html = html.replace('<script src="index.js"></script>', loader + '<script src="index.js"></script>')
html = html.replace('</body>', counter + '\t</body>')
html = html.replace('<title>Geddo</title>', '<title>بيت جدو</title>')
html = html.replace('<meta name="viewport"', '<meta name="theme-color" content="#0a0a10">\n\t\t<meta name="viewport"')
open('build/index.html','w',encoding='utf-8').write(html)
print('patched ok', len(html))

# --- Arabic loading line under the progress bar, visible from the first second
if 'geddo-loading' not in html:
    html = html.replace(
        '<div id="status-notice"></div>',
        '<div id="status-notice"></div>\n'
        '\t\t\t<div id="geddo-loading">بحمّل بيت جدو... استنى شوية</div>')
    html = html.replace(
        '</style>',
        '#geddo-loading { position: fixed; left: 0; right: 0; bottom: 46px; font-size: 18px;'
        ' color: #e6dcc6; text-align: center; direction: rtl; font-family: system-ui, sans-serif; }\n\t</style>')
    open('build/index.html','w',encoding='utf-8').write(html)
    print('loading line added')

# --- force the non-threaded code path so the build does not need
# Cross-Origin Isolation / SharedArrayBuffer (GitHub Pages cannot send COOP/COEP)
js = open('build/index.js', encoding='utf-8').read()
before = js
js = js.replace("'threads': supportsThreads = true,", "'threads': supportsThreads = false,")
js = js.replace("supportsThreads = true;", "supportsThreads = false;")
if js != before:
    open('build/index.js', 'w', encoding='utf-8').write(js)
    print('index.js: threads disabled')
else:
    print('index.js: threads already off')
