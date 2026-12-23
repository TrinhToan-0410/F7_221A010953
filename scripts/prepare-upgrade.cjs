// Tạo hai project thử độc lập trong build/ (gitignore), không sửa app chính.
const fs=require('node:fs'),path=require('node:path'),cp=require('node:child_process');
const root=path.resolve(__dirname,'..'),out=path.join(root,'build','upgrade-fixture');
const files=cp.execFileSync('git',['-C',root,'ls-files','--cached','--others','--exclude-standard','-z'],{encoding:'utf8'}).split('\0').filter(Boolean);
for(const version of [1,2]){
 const dir=path.join(out,'v'+version);fs.mkdirSync(dir,{recursive:true});
 for(const file of files){if(file.startsWith('build/'))throw Error('Tracked build output');const dest=path.join(dir,file);fs.mkdirSync(path.dirname(dest),{recursive:true});fs.copyFileSync(path.join(root,file),dest);}
 for(const file of ['android/app/build.gradle.kts','android/app/src/main/kotlin/vn/edu/vhu/ltdd/f7_ghichu/MainActivity.kt']){
  const dest=path.join(dir,file);const text=fs.readFileSync(dest,'utf8');
  fs.writeFileSync(dest,text.replaceAll('vn.edu.vhu.ltdd.f7_ghichu','vn.edu.vhu.ltdd.f7_ghichu.upgrade'));
 }
 // GeneratedPluginRegistrant.java cũ không được dùng cho build khác biến thể.
 const generated=path.join(dir,'android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java');
 if(fs.existsSync(generated))fs.unlinkSync(generated);
 if(version===1)fs.copyFileSync(path.join(root,'test_support/legacy_v1.dart'),path.join(dir,'lib/main.dart'));
 console.log(dir);
}
