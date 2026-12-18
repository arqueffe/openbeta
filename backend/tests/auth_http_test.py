#!/usr/bin/env python3
"""Checks over real HTTP that only genuine sign-ins are trusted.

Run it against a disposable local WordPress only, with its admin account:
  TOPO_URL=http://127.0.0.1:8081 TOPO_USER=topo-admin TOPO_PASSWORD=... \
    python3 backend/tests/auth_http_test.py
"""

import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request

URL = os.environ['TOPO_URL'].rstrip('/')
USER = os.environ['TOPO_USER']
PASSWORD = os.environ['TOPO_PASSWORD']
if urllib.parse.urlparse(URL).hostname not in ('127.0.0.1', 'localhost'):
  raise SystemExit('Refusing to run against anything but a local server.')


class NoRedirect(urllib.request.HTTPRedirectHandler):
  def redirect_request(self, *args, **kwargs):
    return None


OPENER = urllib.request.build_opener(NoRedirect)
failures = []


def request(path, headers=None, data=None):
  try:
    response = OPENER.open(
        urllib.request.Request(URL + path, data=data, headers=headers or {}),
        timeout=30)
  except urllib.error.HTTPError as error:
    response = error
  return response.status, response.headers, response.read().decode()


def api(path, headers=None, body=None):
  headers = dict(headers or {})
  data = None
  if body is not None:
    data = json.dumps(body).encode()
    headers['Content-Type'] = 'application/json'
  status, _, text = request('/wp-json/crux/v1' + path, headers, data)
  return status, text


def check(name, condition, detail=''):
  print(('ok    ' if condition else 'FAIL  ') + name, '' if condition else detail)
  if not condition:
    failures.append(name)


def sign_in():
  """Signs in on wp-login.php and returns the logged-in cookie."""
  form = urllib.parse.urlencode({'log': USER, 'pwd': PASSWORD}).encode()
  _, headers, _ = request(
      '/wp-login.php', {'Cookie': 'wordpress_test_cookie=WP%20Cookie%20check'}, form)
  for cookie in headers.get_all('Set-Cookie') or []:
    if cookie.startswith('wordpress_logged_in_'):
      return cookie.split(';')[0]
  raise SystemExit('Could not sign in to the local WordPress.')


PATHS = ['/auth/me', '/user/nickname', '/user/ticks', '/user/stats', '/routes']
genuine = sign_in()
name, value = genuine.split('=', 1)
username, expiry, token, signature = urllib.parse.unquote(value).split('|')
later = str(int(time.time()) + 99999)


def cookie(cookie_name, *parts):
  return f'{cookie_name}=' + urllib.parse.quote('|'.join(parts))


forged = {
    'made-up cookie': cookie(name, username, later, 'x', 'x'),
    'made-up cookie, other name': cookie('wordpress_logged_in_x', username, later, 'x', 'x'),
    'stolen session without signature': cookie(name, username, expiry, token, 'x'),
    'extended expiry': cookie(name, username, later, token, signature),
    'two-part cookie': cookie('wordpress_logged_in_x', username, later),
    'empty cookie': name + '=',
}
for label, bad in forged.items():
  for path in PATHS:
    for kind, headers in {
        'cookie': {'Cookie': bad},
        'X-WordPress-Cookie': {'X-WordPress-Cookie': bad},
        'Authorization': {'Authorization': 'WordPress ' + bad},
    }.items():
      status, text = api(path, headers)
      check(f'{label} refused on {path} via {kind}',
            status in (401, 403) and username not in text, f'{status} {text[:90]}')
status, _ = api('/routes', {'Cookie': forged['made-up cookie']}, {'name': 'x'})
check('made-up cookie cannot create routes', status in (401, 403), str(status))
for path in PATHS:
  check(f'signed-out visitor refused on {path}', api(path)[0] in (401, 403))

for path in PATHS:
  check(f'genuine cookie accepted on {path}', api(path, {'Cookie': genuine})[0] == 200)
check('genuine cookie header accepted',
      api('/auth/me', {'X-WordPress-Cookie': genuine})[0] == 200)

status, text = api('/auth/login', body={'username': USER, 'password': PASSWORD})
check('app sign-in works', status == 200)
jwt = json.loads(text)['token']
bearer = {'Authorization': 'Bearer ' + jwt}
for path in ['/auth/validate', '/user/nickname', '/user/ticks', '/routes', '/user/stats',
             '/arcade/leaderboard']:
  status, text = api(path, bearer)
  check(f'app token accepted on {path}', status == 200, f'{status} {text[:90]}')
check('tampered app token refused',
      api('/routes', {'Authorization': 'Bearer ' + jwt[:-4] + 'AAAA'})[0] in (401, 403))

print(f'{len(failures)} failed' if failures else 'All authentication checks passed.')
raise SystemExit(1 if failures else 0)
