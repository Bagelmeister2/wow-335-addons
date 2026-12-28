"""Builds the server settings workbook.

    python make_settings.py path/to/azerothcore-wotlk out.xlsx

The explanations are in settings.txt. Needs openpyxl.
"""
import re,sys,collections as C
from pathlib import Path
from conf_files import parse
AC,OUT,HERE=sys.argv[1],sys.argv[2],Path(__file__).parent
from openpyxl import Workbook
from openpyxl.styles import Font,PatternFill,Alignment,Border,Side
from openpyxl.utils import get_column_letter as L
from openpyxl.worksheet.properties import PageSetupProperties
from openpyxl.formatting.rule import FormulaRule
T={}
for l in open(HERE/'settings.txt',encoding='utf-8'):
    if l.strip(): n,d,v=l.rstrip('\n').split('|'); T[n]=(d,v)
QN={'Poor':'gray','Normal':'white','Uncommon':'green','Rare':'blue','Epic':'purple','Legendary':'orange','Artifact':'artifact','Heirloom':'heirloom'}
for q,c in QN.items():
    if q!='Heirloom': T['Rate.Drop.Item.'+q]=(f'Chance for {c} items to drop','Multiplier')
    T['Rate.SellValue.Item.'+q]=(f'Money vendors pay for {c} items','Multiplier'); T['Rate.BuyValue.Item.'+q]=(f'Price of {c} items at vendors','Multiplier')
BG={'AV':'Alterac Valley','WSG':'Warsong Gulch','WS':'Warsong Gulch','AB':'Arathi Basin','EOTS':'Eye of the Storm','EY':'Eye of the Storm','SOTA':'Strand of the Ancients','SA':'Strand of the Ancients','IC':'Isle of Conquest'}
for k,b in BG.items():
    T['Rate.XP.BattlegroundKill'+k]=(f'Experience for player kills in {b}. Needs Battleground.GiveXPForKills on','Multiplier'); T['Battleground.Override.LowLevels.MinPlayers.'+k]=(f'Players needed per team below the highest level in {b}','Players. 0 = use the general setting')
RK={'NORMAL':'normal enemy','RARE':'rare enemy','ELITE':'elite enemy','RAREELITE':'rare elite enemy','WORLDBOSS':'world boss'}
for k,r in RK.items():
    T['Corpse.Decay.'+k]=(f"How long a {r}'s body stays before it is looted".replace('a elite','an elite'),'Seconds')
    p='Rate.Creature.Normal' if k=='NORMAL' else 'Rate.Creature.Elite.'+('Elite' if k=='ELITE' else k); w=r+('es' if r.endswith('boss') else ''); w={'normal enemy':'normal enemies','rare enemy':'rare enemies','elite enemy':'elite enemies','rare elite enemy':'rare elite enemies','world boss':'world bosses'}[r]
    T[p+'.Damage']=(f'Weapon damage done by {w}','Multiplier'); T[p+'.SpellDamage']=(f'Spell damage done by {w}','Multiplier'); T[p+'.HP']=(f'Health of {w}','Multiplier')
for i in range(6): T[f'Guild.BankTabCost{i}']=(f'Price of guild bank tab {i+1}. The game still shows the usual price','Copper. 10000 = 1 gold')
LG={'root':'everything without its own setting','diff':'server speed','mmaps':'pathfinding','scripts.hotswap':'scripts reloaded while running','server':'general server messages','sql.sql':'database requests that fail','sql.updates':'database updates','sql':'database messages','time.update':'server timing','module':'modules','spells.scripts':'spell scripts'}
for k,v in LG.items(): T['Logger.'+k]=(f'How much to log about {v}, and where it goes','Level 0 (off) to 6 (everything), then outputs')
S=open(AC+'/src/server/game/World/WorldConfig.cpp').read(); live={}
for m in re.finditer(r'SetConfigValue<[^>]+>\([^,]+,\s*"([^"]+)"(.*?)\);\s*\n',S,re.S): live[m[1]]='Reloadable::No' not in m[2]
rows=[]
NICE={'DATABASE & CONNECTIONS':'Database and connections','PLAY TIME LIMIT (CAIS)':'Play time limit','FFAPVP':'Free-for-all PvP','OUTDOORPVP':'Outdoor PvP','AUTOUPDATER':'Database updates','UPDATE SETTINGS':'Database updates','MYSQL SETTINGS':'Database and connections','AUTH SERVER SETTINGS':'Login server','METRIC':'Performance graphs','PLAYER DUMP':'Character files','CUSTOM':'Other','CHEAT':'Convenience and cheats','PACKET SPOOF PROTECTION SETTINGS':'Fake message protection','CRYPTOGRAPHY':'Two-step login','STATS':'Stat limits','ACCOUNT':'Trial accounts'}
for f in('worldserver','authserver'):
    for x in parse(f'{AC}/src/server/apps/{f}/{f}.conf.dist'):
        s=x['sec']; s=NICE.get(s) or re.sub(r' settings$','',s.capitalize()); d=x['default'].strip(); 
        if len(d)>1 and d[0]=='"'==d[-1]: d=d[1:-1]
        v=int(d) if re.fullmatch(r'-?\d+',d) else float(d) if re.fullmatch(r'-?\d+\.\d+',d) else d
        t=T[x['name']]; ch=('Yes' if live[x['name']] else 'No, restart') if f=='worldserver' and x['name'] in live else 'No, restart'
        rows.append((x['name'],v if v!='' else '(empty)',t[0],t[1],s,f+'.conf',ch))
if __name__=='__main__':
    F=lambda **k:Font(name='Arial',size=10,**k); base,bold,grey=F(),F(bold=True),F(color='7A7A7A',italic=True); hf=F(bold=True,color='FFFFFF'); hfill=PatternFill('solid',fgColor='1D4566'); yel=PatternFill('solid',fgColor='FFF9DB'); top=Alignment(vertical='top',wrap_text=True); ctr=Alignment(vertical='top',horizontal='center'); thin=Side(style='hair',color='C9D1D8')
    wb=Workbook(); ws=wb.active; ws.title='Settings'
    ws.append(['Setting','Default','What It Does','Values','Section','File','Change While Running?','Your Value','Different?'])
    for i,r in enumerate(rows,2): ws.append(list(r)+[None,f'=IF(H{i}="","",IF(H{i}=B{i},"No","Yes"))'])
    for row in ws.iter_rows(min_row=2):
        for c in row: c.font=base; c.alignment=top; c.border=Border(bottom=thin)
        row[0].font=bold; row[1].alignment=Alignment(vertical='top',horizontal='left',wrap_text=True); row[6].alignment=ctr; row[8].alignment=ctr; row[7].fill=yel; row[7].font=F(color='0000FF'); row[7].alignment=Alignment(vertical='top',horizontal='left',wrap_text=True)
        if row[1].value=='(empty)': row[1].font=grey
        row[1].number_format=row[7].number_format='General'
    for c in ws[1]: c.font=hf; c.fill=hfill; c.alignment=Alignment(horizontal='center',vertical='center',wrap_text=True)
    ws.row_dimensions[1].height=30
    for i,w in enumerate([46,25,62,44,25,17,14,22,11],1): ws.column_dimensions[L(i)].width=w
    ws.freeze_panes='B2'; ws.auto_filter.ref=f'A1:I{len(rows)+1}'; ws.sheet_properties.pageSetUpPr=PageSetupProperties(fitToPage=True); ws.page_setup.orientation='landscape'; ws.page_setup.fitToHeight=0; ws.print_title_rows='1:1'
    ws.conditional_formatting.add(f'I2:I{len(rows)+1}',FormulaRule(formula=['$I2="Yes"'],fill=PatternFill('solid',bgColor='FFD9A0'),font=Font(bold=True)))
    s=wb.create_sheet('Guide'); s.sheet_view.showGridLines=False
    s['A1']='AzerothCore server settings'; s['A1'].font=Font(name='Arial',size=15,bold=True,color='1D4566'); n=len(rows)+1
    def table(r,head,data):
        for j,h in enumerate(head,1): c=s.cell(r,j,h); c.font=hf; c.fill=hfill; c.alignment=Alignment(vertical='center',wrap_text=True)
        for i,d in enumerate(data,r+1):
            for j,v in enumerate(d,1): c=s.cell(i,j,v); c.font=bold if j==1 else base; c.alignment=top
        return r+len(data)+2
    def head(r,t): s.cell(r,1,t).font=Font(name='Arial',size=12,bold=True,color='1D4566'); return r+1
    r=head(3,'How to use this workbook')
    for a,b in [('Your Value','Type your own setting in the yellow cells on the Settings sheet. "Different?" then shows Yes where it does not match the default. Text must match exactly.'),
      ('Changing the server','This workbook does not change your server. Edit worldserver.conf or authserver.conf in the server\'s etc folder. If a file is missing, copy the .conf.dist version and remove .dist from the name.'),
      ('Change While Running?','Yes means you can edit the file and type .reload config. Otherwise restart the server.'),
      ('Quotation marks','Text values need quotation marks in the file, such as DataDir = ".". They are left out here.'),
      ('Multiplier','1 is normal, 2 is double and 0.5 is half.'),('Money','Counted in copper: 100 copper is 1 silver, and 10,000 copper is 1 gold.'),('Time','1,000 milliseconds is 1 second, 60,000 is 1 minute and 3,600,000 is 1 hour.'),
      ('Add up / Mask','Each choice has a number. Add the numbers of the ones you want, such as 1 + 4 = 5.'),('Modules','Modules have their own settings files and are not listed here.'),
      ('Source','Setting names, defaults and reload behavior: AzerothCore (GPL-2.0), commit 3d06f4f, 28 December 2026, github.com/azerothcore/azerothcore-wotlk. The explanations were written for this workbook. Other versions may differ.')]:
        s.cell(r,1,a).font=bold; s.cell(r,1).alignment=Alignment(vertical='top'); s.merge_cells(start_row=r,start_column=2,end_row=r,end_column=4); c=s.cell(r,2,b); c.font=base; c.alignment=top; s.row_dimensions[r].height=15*max(1,-(-len(b)//88)); r+=1
    r=head(r+1,'Example'); r=table(r,['Setting','Default','Your value','Different?'],[('Rate.XP.Kill',1,3,'=IF(C{0}="","",IF(C{0}=B{0},"No","Yes"))'.format(r+1))]); s.cell(r-2,3).fill=yel
    r=head(r,'Good settings to look at first'); top20=['Rate.XP.Kill','Rate.XP.Quest','Rate.Drop.Item.Rare','Rate.Drop.Item.Epic','Rate.Drop.Money','Rate.Honor','Rate.Reputation.Gain','MaxPlayerLevel','StartPlayerLevel','StartPlayerMoney','MaxPrimaryTradeSkill','InstantFlightPaths','AlwaysMaxSkillForLevel','AllowTwoSide.Interaction.Group','AllowTwoSide.Interaction.Auction','GameType','PlayerLimit','MailDeliveryDelay','CharDelete.Method','ItemDelete.Method']
    by={x[0]:x for x in reversed(rows)}; r=table(r,['Setting','Default','What it does','Values'],[(k,by[k][1],by[k][2],by[k][3]) for k in top20])
    r=head(r,'Protect these'); r=table(r,['Setting','Why'],[('LoginDatabaseInfo, WorldDatabaseInfo, CharacterDatabaseInfo','They hold your database password. Change the default, acore, and do not share the file.'),('TOTPMasterSecret, Metric.InfluxDB.Token','Secret keys. Keep them private.'),('Ra.Enable, SOAP.Enabled','Remote control of your server. Leave off unless needed, and limit who can connect.')])
    for rr in range(r-5,r-1): s.merge_cells(start_row=rr,start_column=2,end_row=rr,end_column=4)
    r=head(r,'Settings by section'); secs=[k for k,_ in C.Counter(x[4] for x in rows).most_common()]; r0=r+1
    r=table(r,['Section','Settings'],[(k,f'=COUNTIF(Settings!$E$2:$E${n},A{r0+i})') for i,k in enumerate(secs)]+[('Total',f'=SUM(B{r0}:B{r0+len(secs)-1})')]); s.cell(r-2,2).font=bold
    for col,w in zip('ABCD',(34,26,58,44)): s.column_dimensions[col].width=w
    for rr in range(1,r):
        c=s.cell(rr,2); 
        if isinstance(c.value,(int,float)) or str(c.value)[:1]=='=': c.alignment=Alignment(horizontal='left',vertical='top')
    s.sheet_properties.pageSetUpPr=PageSetupProperties(fitToPage=True); s.page_setup.fitToHeight=0
    wb.properties.title='AzerothCore server settings'; wb.properties.creator=''; wb.save(OUT)
    print(len(rows),C.Counter(x[6] for x in rows),len(secs),secs[:60]); print('not in WorldConfig',len([x for x in rows if x[5][0]=='w' and x[0] not in live]))
