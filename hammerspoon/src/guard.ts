// 失敗を画面で知らせ、1 つの失敗でほかのキーまで使えなくならないようにする。
// 詳しいエラーは Hammerspoon 2 の Console に残す。

export function notify(text: string, seconds = 6) {
  console.warn(text)
  hs.ui.alert(text).duration(seconds).show()
}

export function logError(name: string, err: unknown) {
  console.error(`${name}: ${err}\n${err instanceof Error ? err.stack : ''}`)
}

// fn を実行し、エラーが起きたら知らせる。fn が async なら、終わるまでのエラーも拾う
export async function run(name: string, fn: () => void | Promise<void>) {
  try {
    await fn()
  } catch (err) {
    logError(name, err)
    notify(`${name}でエラーが起きました。詳しくは Hammerspoon 2 の Console にあります`)
  }
}

// 設定の一部を読み込む。失敗しても、残りの設定の読み込みは続ける
export function section(name: string, fn: () => void) {
  try {
    fn()
  } catch (err) {
    logError(name, err)
    notify(`${name}を読み込めなかったので、使えません。詳しくは Hammerspoon 2 の Console にあります`, 10)
  }
}

// キーを割り当てる
export function bind(name: string, mods: string[], key: string, fn: () => void | Promise<void>) {
  if (!hs.hotkey.bind(mods, key, () => { run(name, fn) })) {
    notify(`${name}のキーを登録できませんでした。ほかのアプリが使っていないか確かめてください`, 10)
  }
}

// ウィンドウを動かせない状態なら、その理由を返す。問題がなければ null
export function windowProblem(): string | null {
  if (!hs.permissions.checkAccessibility()) {
    return 'Hammerspoon 2 にアクセシビリティの許可がありません。System Settings > Privacy & Security で許可してください'
  }
  // 許可があっても、画面のロック中などは、ウィンドウの代わりに別のものが返ったり、何も返らなかったりする
  let unreadable = hs.screen.all().some(screen => (screen.currentSpace?.windowIDs() ?? []).length > 0)
  for (const app of hs.application.runningApplications()) {
    if (app.kind === 'background') continue
    const wins: HSAXElement[] = app.axElement()?.attributeValue('AXWindows') ?? []
    if (wins.some(win => win.role === 'AXWindow')) return null
    if (wins.length > 0 && app.bundleID !== 'com.apple.finder') unreadable = true // Finder はデスクトップも返す
  }
  return unreadable ? 'ウィンドウを読み取れません。Mac を再起動しても直らなければ、Hammerspoon 2 の許可を入れ直してください' : null
}

export function sleep(seconds: number) {
  return new Promise<void>(resolve => { hs.timer.doAfter(seconds, () => resolve()) })
}
