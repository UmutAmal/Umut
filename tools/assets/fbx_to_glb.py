"""Blender ile FBX → GLB toplu dönüştürücü (headless).

NEDEN: Quaternius paketlerinin çoğu yalnız FBX içeriyor (614 dosya) ve Godot
FBX'i doğrudan okumuyor. Blender her ikisini de bildiği için köprü olarak
kullanılıyor: içe aktar, GLB olarak dışa aktar, sahneyi temizle.

Blender içinden çağrılır:
    blender -b -P tools/assets/fbx_to_glb.py -- <kaynak_kok> <hedef_kok>
"""
import sys, os, bpy

argv = sys.argv[sys.argv.index("--") + 1:]
kaynak, hedef = argv[0], argv[1]
sayac = 0
for kok, _dirs, dosyalar in os.walk(kaynak):
    for d in dosyalar:
        if not d.lower().endswith(".fbx"):
            continue
        src = os.path.join(kok, d)
        rel = os.path.relpath(kok, kaynak)
        out_dir = os.path.join(hedef, rel)
        os.makedirs(out_dir, exist_ok=True)
        out = os.path.join(out_dir, os.path.splitext(d)[0] + ".glb")
        if os.path.exists(out) and os.path.getsize(out) > 100:
            continue
        # SAHNEYİ TEMİZLE: her dosya kendi başına dışa aktarılmalı, yoksa
        # bir öncekinin nesneleri de pakete karışır.
        bpy.ops.wm.read_factory_settings(use_empty=True)
        try:
            bpy.ops.import_scene.fbx(filepath=src)
            # `export_apply=False` ŞART.
            #
            # `True` verince Blender TÜM değiştiricileri uyguluyor — ARMATURE
            # (deri) değiştiricisi dâhil. Deriye bağlı bir mesh'te bu, modeli
            # dinlenme pozuna DÜZLEŞTİRİYOR: Godot'ta sınırlayıcı kutu
            # (2.0, 1.0, 0.0) çıktı, yani derinliği sıfır, ve karakter hiç
            # görünmedi. Statik proplarda zararsız, karakterlerde ölümcül.
            bpy.ops.export_scene.gltf(filepath=out, export_format="GLB",
                                      export_apply=False, export_skins=True,
                                      export_animations=True)
            sayac += 1
        except Exception as e:
            print("ATLANDI", d, str(e)[:70])
print("DÖNÜŞTÜRÜLEN: %d" % sayac)
