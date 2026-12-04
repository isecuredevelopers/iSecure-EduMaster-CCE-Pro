@echo off
echo ========================================================
echo  iSecure EduMaster CCE Pro - GitHub Push and Deploy
echo  Repository: https://github.com/isecuredevelopers/iSecure-EduMaster-CCE-Pro
echo ========================================================
echo.

cd /d "%~dp0"

echo [1/3] Adding files to Git...
git add .
git commit -m "feat: release v1.5.6 - remove eBalbharati portal button and enforce student class isolation" 2>nul

echo.
echo [2/3] Creating Release Tag v1.5.6...
git tag -fa v1.5.6 -m "iSecure EduMaster CCE Pro Release v1.5.6"

echo.
echo [3/3] Pushing code and tags to GitHub...
echo (जर ब्राउझर किंवा लॉगिन विंडो उघडली, तर कृपया GitHub वर Sign In / Authorize करा)
git push -u origin main
git push origin v1.5.6 --force

echo.
echo ========================================================
echo  यशस्वी! सर्व कोड आणि रिलीज टॅग GitHub वर पुश झाले आहेत.
echo  GitHub Actions वर्कफ्लो तपासण्यासाठी:
echo  https://github.com/isecuredevelopers/iSecure-EduMaster-CCE-Pro/actions
echo ========================================================
pause
