2. Verifica que exista el archivo de credenciales
Get-ChildItem serviceAccountKey.json
3. Ejecutar en modo prueba (sin subir a Firebase)
python scripts\upload_cleaned_gtfs_to_firebase.py --dry-run
4. Subir a Firebase
python scripts\upload_cleaned_gtfs_to_firebase.py --project-id trufi-track-app --service-account .\serviceAccountKey.json
5. Borrar primero las colecciones y volver a cargar
<!-- python scripts\upload_cleaned_gtfs_to_firebase.py --project-id trufi-track-app --service-account .\serviceAccountKey.json --clear -->