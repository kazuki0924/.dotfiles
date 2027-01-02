// Surfingkeys の設定。標準のキーに足すものだけを書く。
// 読み込ませ方は chrome/RUNBOOK.md、キーの一覧は chrome/CHEATSHEET.md にある。
// 変えたら、開いているページを 2 回読み込み直すと反映される(1 回目で読み込み、2 回目から動く)。

// 仕分け前のブックマークを入れるフォルダの名前
const STAGING = '🧊 icebox';

const say = (message) => api.Front.showBanner(message, 2000);
const call = (action, args) => new Promise((resolve) => api.RUNTIME(action, args, resolve));

// フォルダ名は「絵文字 英語」が基本で、絵文字だけ、英語だけでも同じものとして扱う
// (決まりは chrome/RUNBOOK.md の「フォルダの名前」)
const names = (name) => {
  const full = name.replace(/\uFE0F/g, '').trim(); // 絵文字の見た目を決める、目に見えない文字を除く
  const [, emoji, word] = full.match(/^([^\p{L}\p{N}\s]+)\s+(.+)$/u) || [];
  return emoji ? [full, emoji, word] : [full];
};
const same = (a, b) => names(a).includes(names(b)[0]) || names(b).includes(names(a)[0]);

// 今のページを、フォルダを選ばずに icebox へ入れる。タブがグループに入っていれば、icebox の中の
// グループと同じ名前のフォルダへ入れる(なければ作る)。ブックマークに残っていれば true を返す。
// 標準の ab は、登録済みのページだと元のブックマークを消して作り直すので、こちらは登録済みなら何もしない
async function stage() {
  const { bookmarks } = await call('getBookmark');
  if (bookmarks.length > 0) {
    say('登録済みです');
    return true;
  }
  const { folders } = await call('getBookmarkFolders');
  const staging = folders.find((folder) => same(folder.title.split('/').at(-2), STAGING));
  if (!staging) {
    say(`${STAGING} フォルダがありません`);
    return false;
  }
  const { groups } = await call('getTabGroups');
  const group = groups.find((g) => g.active)?.title.trim();
  const inside = folders.filter((folder) => folder.title.startsWith(staging.title) && folder.id !== staging.id);
  const existing = group && inside.find((folder) => same(folder.title.slice(staging.title.length, -1), group));
  const page = {
    url: location.href,
    title: document.title,
    folder: (existing || staging).id,
    path: group && !existing ? [group] : [], // ここに書いた名前のフォルダが作られる
  };
  const { bookmark } = await call('createBookmark', { page });
  const name = group ? `${STAGING}/${group}` : STAGING;
  say(bookmark ? `${name} に追加しました` : `${name} に追加できませんでした`);
  return Boolean(bookmark);
}

api.mapkey('aa', '#8Bookmark current page to icebox', stage);

// ブックマークに残せたときだけ閉じる
api.mapkey('ax', '#8Bookmark current page to icebox and close tab', async () => {
  if (!(await stage())) return;
  api.RUNTIME.repeats = 1; // 閉じるタブの数。版によっては初期値がないので、必ず 1 つだけにする
  api.RUNTIME('closeTab');
});

// 標準の T は今のウィンドウのタブだけなので、全部のウィンドウから探すキーを足す
api.mapkey('at', '#3Search tabs in all windows', () => api.Front.openOmnibar({ type: 'Tabs' }));
