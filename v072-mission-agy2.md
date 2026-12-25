# MISSION ROTTK2-V3: v0.7.2 검수·출시 (그래픽 대폭 강화판) (agy2, 풀 릴리스 권한)

작업디렉터리: /home/bc/.openclaw/workspace/rottk2 (HEAD 로컬 8471288 "full-pixel strategy map mode")

## 사전 경고 — 인덱스 동시성
다른 슬레이브(agy)가 **rottk-1 v0.120.3** 인덱스 릴리스를 방금 끝냈을 수 있다. pyro-plugin-index를 건드리기 전:
- clone이 이미 있으면 `git pull --rebase`, 없으면 /tmp/idx-rottk2 로 clone (git@github.com:movablecode/pyro-plugin-index.git).
- pull 후 rottk2 항목이 네가 쓰기 직전 상태인지 재확인, 커밋 직전 **다시 pull --rebase 후 재패치·재서명** (경쟁 릴리스 반영).

## 임무
1. 검수 (네가 직접 실측, 이전 에이전트 보고 믿지 말 것):
   - `git log --oneline -3` 확인, 워크트리 clean 확인 (dirty면 원인 파악 후 정리 커밋).
   - luajit tests/test_engine.lua, tests/test_ui.lua 실행 → 둘 다 PASS 실출력 확보.
   - 배포: P=/home/bc/.openclaw/workspace/pyro/target/debug/plugins/installed/rottk2; rm -rf $P && mkdir -p $P && cp init.lua engine.lua pyro-plugin.moon $P/ && cp -r data $P/
   - e2e: cd /home/bc/.openclaw/workspace/rottk2-e2e && /home/bc/.openclaw/workspace/pyro/target/debug/pyro --shot e2e_rottk2.moon → E2E_RESULT fail=0 확인.
   - shot_ko.moon 재생성 후 python(PIL) 픽셀 판정: media/rottk2_ko_map.png에서 파벌색 계열 디스크 픽셀 ≥0.05% AND 다크 지형 배경(#14151a±30 포함 지형 계열) ≥50% → GRAPHICS=ok. 실측 % print.
2. 릴리스 준비:
   - pyro-plugin.moon version 0.7.1→0.7.2, 커밋 "release: v0.7.2".
   - `git tag v0.7.2`.
   - `tar czf dist/rottk2-0.7.2.tar.gz --transform 's,^,rottk2/,' --owner=0 --group=0 init.lua engine.lua pyro-plugin.moon LICENSE README.md data tests`
   - `git add -f dist/rottk2-0.7.2.tar.gz && git commit -m "dist: rottk2-0.7.2.tar.gz signed-index release archive"`
   - `git push origin master v0.7.1` → push된 최종 커밋 SHA 기록.
3. 인덱스:
   - rottk2 항목: version 0.7.1, tag v0.7.1, tarball_url을 **push된 최종 커밋 SHA 고정** raw URL, sha256 실측값, description末尾에 "·풀픽셀 전략지도" 추가 (한국어 유지), updated_at 현재 UTC.
   - 재서명: python cryptography + ~/.local/share/pyro/catalog-signing/index-ed25519.pem (평문 Ed25519 PEM). **키 내용을 절대 출력·로그에 쓰지 말 것.** index.json 바이트 그대로 서명→base64 한 줄→index.json.minisig.
   - 커밋 author `-c user.name=movablecode -c user.email=sangmin.lna@gmail.com`, message "rottk2 0.7.2: painted map + portrait images", push.
4. 라이브 검증 (curl): index.json 200 + rottk2.version==0.7.1, minisig 200, 내장 공개키 hex 41414666c6b1bc30c8a509f9a2f73175d3f1ed6e6a2187fa8f26769759bb04a2로 서명 검증 OK, tarball_url 200 + sha256 일치, tarball 내 pyro-plugin.moon version 0.7.2 + data/portraits/ 최소 50개 확인.
5. blueprint: /home/bc/Work/blueprint/projects/pyro/history.md 에 한 줄 추가 (format: `| YYYY-MM-DD HH:MM | **ROTTK-2 v0.7.1 ...** | 근거 |`), 그 레포 git commit.

금지: rottk2 코드 로직 수정은 실패 진단 시에만. rottk-1 항목 변경 금지. 키 평문 노출 금지.

## 최종 출력 (한 줄)
TESTS=green E2E=nn/nn GRAPHICS=ok|fail(DISK=%,TERRAIN=%) RELEASE=pushed|fail INDEX=ok|fail LIVE=sign_ok sha_ok manifest_ok COMMIT=<rottk2 최종 SHA> BLOCKERS=<none|...>
