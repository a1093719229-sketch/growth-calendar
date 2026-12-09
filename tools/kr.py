# 한국 공휴일·대체공휴일·24절기 → kr.json (2026-2030)
# 공휴일: 관공서의 공휴일에 관한 규정(2026년 제헌절·노동절 포함) 규칙으로 계산. 선거일·임시공휴일은 따로 HOLI_EXTRA에 넣는다.
# 절기: 태양 황경 15° 배수 시각(한국 표준시) — ephem으로 계산.
import datetime as dt, json, math, ephem
from korean_lunar_calendar import KoreanLunarCalendar
Y0,Y1=2026,2030
HOLI_EXTRA={'2026-06-03':'지방선거일','2028-04-12':'국회의원선거일'}
def lunar(y,m,d):
    c=KoreanLunarCalendar();c.setLunarDate(y,m,d,False);return dt.date.fromisoformat(c.SolarIsoFormat())
def lunar_eve(y):  # 설 전날 = 설날 하루 전
    return lunar(y,1,1)-dt.timedelta(1)
H={}
def add(d,n):H.setdefault(d,[]).append(n)
for y in range(Y0,Y1+1):
    D=lambda m,d:dt.date(y,m,d)
    add(D(1,1),'신정')
    s=lunar(y,1,1);[add(s+dt.timedelta(i),'설날' if i==0 else '설 연휴') for i in (-1,0,1)]
    add(D(3,1),'삼일절');add(D(5,1),'노동절');add(D(5,5),'어린이날');add(lunar(y,4,8),'부처님오신날')
    add(D(6,6),'현충일');add(D(7,17),'제헌절');add(D(8,15),'광복절')
    c=lunar(y,8,15);[add(c+dt.timedelta(i),'추석' if i==0 else '추석 연휴') for i in (-1,0,1)]
    add(D(10,3),'개천절');add(D(10,9),'한글날');add(D(12,25),'성탄절')
for k,v in HOLI_EXTRA.items():add(dt.date.fromisoformat(k),v)
base={d:list(v) for d,v in H.items()}
def free(d):return d.weekday()==6 or d in H or (d.weekday()==5)
def nxt(d):
    d+=dt.timedelta(1)
    while d.weekday()>=5 or d in H:d+=dt.timedelta(1)
    return d
SUB={'삼일절','노동절','어린이날','부처님오신날','제헌절','광복절','개천절','한글날','성탄절'}
for y in range(Y0,Y1+1):
    for name,ds in (('설날',[d for d,v in base.items() if d.year==y and any(x.startswith('설') for x in v)]),('추석',[d for d,v in base.items() if d.year==y and any(x.startswith('추석') for x in v)])):
        ds=sorted(ds);hit=sum(1 for d in ds if d.weekday()==6 or len(base[d])>1)
        last=ds[-1]
        for _ in range(hit):last=nxt(last);add(last,f'대체공휴일({name})')
    for d,v in sorted(base.items()):
        if d.year!=y:continue
        for n in v:
            if n in SUB and (d.weekday()>=5 or len(base[d])>1):add(nxt(d),f'대체공휴일({n})')
TERMS='춘분 청명 곡우 입하 소만 망종 하지 소서 대서 입추 처서 백로 추분 한로 상강 입동 소설 대설 동지 소한 대한 입춘 우수 경칩'.split()
T={}
for y in range(Y0-1,Y1+1):
    t=ephem.Date(f'{y}/1/1')
    for k in range(30):
        # 다음 황경 15° 배수 찾기
        def lon(x):
            s=ephem.Sun();s.compute(ephem.Date(x),epoch=ephem.Date(x));return math.degrees(ephem.Ecliptic(s,epoch=ephem.Date(x)).lon)
        L=lon(t);tgt=(math.floor(L/15)+1)*15%360
        a,b=float(t),float(t)+20
        f=lambda x:((lon(x)-tgt+180)%360)-180
        for _ in range(60):
            m=(a+b)/2
            if f(m)<0:a=m
            else:b=m
        when=ephem.Date(b).datetime()+dt.timedelta(hours=9)
        if when.year==y:T[when.date().isoformat()]=TERMS[int(tgt//15)%24]
        t=ephem.Date(b+0.5)
out={'note':'공휴일은 규정 규칙으로 계산(선거일·임시공휴일은 발표되면 추가). 절기는 천문 계산.',
 'holidays':{d.isoformat():v for d,v in sorted(H.items())},'terms':dict(sorted(T.items()))}
json.dump(out,open('kr.json','w'),ensure_ascii=False,indent=0)
