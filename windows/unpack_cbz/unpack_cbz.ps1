param (
    [Parameter(Mandatory=$true)]
    [string]$sourcePath,

    [Parameter(Mandatory=$true)]
    [string]$unpackPath,

    [Parameter(Mandatory=$true)]
    [string]$movePath
)

# Unpack CBZ files and move them to a separate directory

# Ensure target directories exist
$null = New-Item -ItemType Directory -Force -Path $unpackPath
$null = New-Item -ItemType Directory -Force -Path $movePath

# Find all .cbz files in the Downloads folder
$cbzFiles = Get-ChildItem -Path $sourcePath -Filter "*.cbz" -File

if ($cbzFiles.Count -eq 0) {
    Write-Host "No .cbz files found in $sourcePath" -ForegroundColor Yellow
    Exit
}

# Load the required .NET assembly for zip handling
Add-Type -AssemblyName System.IO.Compression.FileSystem

foreach ($file in $cbzFiles) {
    Write-Host "Processing: $($file.Name)" -ForegroundColor Cyan
    
    # 1. Extract to unpackPath with overwrite
    try {
        # Open the CBZ/ZIP file
        $archive = [System.IO.Compression.ZipFile]::OpenRead($file.FullName)
        
        foreach ($entry in $archive.Entries) {
            # Define target path for each file inside the archive
            $targetPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($unpackPath, $entry.FullName))
            
            # Prevent directory traversal attacks
            if (-not $targetPath.StartsWith($unpackPath, [System.StringComparison]::OrdinalIgnoreCase)) {
                throw "Archive entry tries to escape target directory."
            }

            # Create subdirectory inside unpackPath if the entry is a folder
            if ($entry.FullName.EndsWith("/")) {
                $null = New-Item -ItemType Directory -Force -Path $targetPath
            } else {
                # Ensure parent folder exists
                $null = New-Item -ItemType Directory -Force -Path (Split-Path $targetPath)
                # Extract and overwrite if file exists
                [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $targetPath, $true)
            }
        }
        $archive.Dispose()
        Write-Host "  -> Successfully extracted to ${targetPath}" -ForegroundColor Green
    }
    catch {
        Write-Host "  -> Failed to extract $($file.Name): $_" -ForegroundColor Red
        if ($archive) { $archive.Dispose() }
        continue # Skip to next file if extraction fails
    }

    # 2. Move the original .cbz file to movePath with overwrite
    $destinationFile = Join-Path $movePath $file.Name
    
    Move-Item -LiteralPath $file.FullName -Destination $destinationFile -Force
    Write-Host "  -> Moved original file to ${destinationFile}" -ForegroundColor Green
}


# Fix extensions
Get-ChildItem -Path "${unpackPath}" -Recurse -File | 
    Where-Object { $_.Extension -match '#.+' } | 
    ForEach-Object {
        $NewName = $_.FullName.Split('#')[0]
        
        Write-Host "Fixing: " -NoNewline
        Write-Host $_.FullName -ForegroundColor Yellow -NoNewline
        Write-Host " -> " -NoNewline
        Write-Host $NewName -ForegroundColor Green
        
        Move-Item -LiteralPath $_.FullName -Destination $NewName -Force
    }

Write-Host "Process complete!" -ForegroundColor Magenta
