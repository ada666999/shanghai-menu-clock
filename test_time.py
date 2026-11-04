import os
import subprocess
from pathlib import Path

binary = Path(__file__).parent / 'build/上海时间.app/Contents/MacOS/ShanghaiClock'
cases = {
    '2026-11-04T05:49:00Z': '11月4日 周三 13:49',
    '2026-11-04T15:59:00Z': '11月4日 周三 23:59',
    '2026-11-04T16:00:00Z': '11月5日 周四 00:00',
    '2026-03-08T06:59:00Z': '3月8日 周日 14:59',
    '2026-03-08T07:00:00Z': '3月8日 周日 15:00',
    '2026-11-01T05:59:00Z': '11月1日 周日 13:59',
    '2026-11-01T06:00:00Z': '11月1日 周日 14:00',
    '2026-12-31T16:00:00Z': '1月1日 周五 00:00',
}
for zone in ('America/New_York', 'Europe/London'):
    for instant, expected in cases.items():
        result = subprocess.check_output([binary, '--format-date', instant], env={**os.environ, 'TZ': zone}, text=True).strip()
        assert result == expected, (zone, instant, result, expected)
print(f'PASS: {len(cases)*2} timezone, midnight, year-rollover and DST checks')
