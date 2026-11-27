function clean(item)
{
    if (item.length>=2 && item.indexOf('"')===0 && item.lastIndexOf('"')===item.length-1) return item.substring(1, item.length-1);
        else return item;
}
function match(pat,str){
    let rgx = new RegExp(clean(pat))
    return rgx.test(str)
}
function sub(str){
    const fallback = "NixOS";
    const displayValue = value => {
        const text = String(value ?? "").trim();
        return !text || text.toLowerCase() === "default" ? fallback : text;
    };
    const appName = displayValue(activeTaskItem?.appName);
    const windowTitle = displayValue(activeTaskItem?.title);
    const activityName = displayValue(fullActivityInfo?.name);
    return String(str ?? "").replace(/%[awq]/g, token => {
        if (token === "%a") return appName;
        if (token === "%w") return windowTitle !== fallback ? windowTitle : appName;
        if (token === "%q") return activityName;
        return fallback;
    });
}
function substitute() {
    let minSize = Math.min(cfg.subsMatchApp.length, cfg.subsReplace.length,cfg.subsMatchTitle.length)

    let appName=activeTaskItem.appName, title=activeTaskItem.title
    let text= appName === title ? cfg.txtSameFound : cfg.txt

    for(let i=0; i<minSize; i++){
        if(match(cfg.subsMatchApp[i],appName) && match(cfg.subsMatchTitle[i],title)){
            text = clean(cfg.subsReplace[i])
        }
    }
    return sub(text)
}
function altSubstitute() {
    return sub(cfg.altTxt)
}
function getText() {
    if(isActiveWindowMaximized) return Tools.substitute()
    else if(cfg.filterByMaximized) return Tools.altSubstitute()
    else if(existsWindowActive) return Tools.substitute()
    else return Tools.altSubstitute()
}
function getIcon() {
    // Honor the hide-icon setting before resolving the active window icon.
    if(cfg.noIcon) return ""
    if((existsWindowActive&&!cfg.filterByMaximized)||(cfg.filterByMaximized&&isActiveWindowMaximized)) return activeTaskItem.icon
    else if(cfg.activityIcon) return fullActivityInfo.icon
    else return cfg.customIcon
}
function getElide(val) {
    switch(val) {
        case 0: return Text.ElideNone
        case 1: return Text.ElideLeft
        case 2: return Text.ElideMiddle
        case 3: return Text.ElideRight
    }
}
