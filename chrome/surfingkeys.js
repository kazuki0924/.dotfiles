// Surfingkeys の設定。標準のキーに足すものだけを書く。
// 読み込ませ方は chrome/RUNBOOK.md、キーの一覧は chrome/CHEATSHEET.md にある。
// 変えたら、開いているページを 2 回読み込み直すと反映される(1 回目で読み込み、2 回目から動く)。

// 仕分け前のブックマークを入れるフォルダの名前
const STAGING = 'stg';

// aa: 今のページを、フォルダを選ばずに stg へ入れる。
// 標準の ab は、登録済みのページだと元のブックマークを消して作り直すので、aa は登録済みなら何もしない
api.mapkey('aa', '#8Bookmark current page to stg', () => {
  const say = (message) => api.Front.showBanner(message, 2000);
  api.RUNTIME('getBookmark', null, ({ bookmarks }) => {
    if (bookmarks.length > 0) {
      say('登録済みです');
      return;
    }
    api.RUNTIME('getBookmarkFolders', null, ({ folders }) => {
      const staging = folders.find((folder) => folder.title.endsWith(`/${STAGING}/`));
      if (!staging) {
        say(`${STAGING} フォルダがありません`);
        return;
      }
      const page = { url: location.href, title: document.title, folder: staging.id, path: [] };
      api.RUNTIME('createBookmark', { page }, () => say(`${STAGING} に追加しました`));
    });
  });
});
