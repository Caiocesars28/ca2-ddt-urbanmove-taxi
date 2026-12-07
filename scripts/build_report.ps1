<#
.SYNOPSIS
    Builds the CA2 DDT Word report (.docx) with CCT College Dublin Cover Sheet.
.DESCRIPTION
    Pure PowerShell 5.1 OOXML generator (no external dependencies required).
    Outputs: CA2_DDT_Caio_Carvalho_2024285.docx
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir
$outputDocx = Join-Path $projectRoot 'CA2_DDT_Caio_Carvalho_2024285.docx'

function Escape-Xml {
    param([string]$Text)
    if ($null -eq $Text) { return '' }
    return [System.Security.SecurityElement]::Escape($Text)
}

function New-RunXml {
    param(
        [string]$Text,
        [switch]$Bold,
        [switch]$Italic,
        [string]$Color = '1F2937',
        [int]$SizeHalfPt = 22,
        [string]$Font = 'Calibri'
    )
    $bXml = if ($Bold) { '<w:b/>' } else { '' }
    $iXml = if ($Italic) { '<w:i/>' } else { '' }
    $escaped = Escape-Xml $Text
    return "<w:r><w:rPr><w:rFonts w:ascii=`"$Font`" w:hAnsi=`"$Font`"/>$bXml$iXml<w:color w:val=`"$Color`"/><w:sz w:val=`"$SizeHalfPt`"/><w:szCs w:val=`"$SizeHalfPt`"/></w:rPr><w:t xml:space=`"preserve`">$escaped</w:t></w:r>"
}

function New-ParagraphXml {
    param(
        [string]$RunsXml,
        [string]$Align = 'left',
        [int]$SpaceBefore = 0,
        [int]$SpaceAfter = 140,
        [int]$Line = 276,
        [string]$BottomBorderColor = '',
        [int]$IndentLeft = 0,
        [int]$Hanging = 0
    )
    $borderXml = ''
    if ($BottomBorderColor -ne '') {
        $borderXml = "<w:pBdr><w:bottom w:val=`"single`" w:sz=`"8`" w:space=`"4`" w:color=`"$BottomBorderColor`"/></w:pBdr>"
    }
    $indXml = ''
    if ($IndentLeft -gt 0 -or $Hanging -gt 0) {
        $indXml = "<w:ind w:left=`"$IndentLeft`" w:hanging=`"$Hanging`"/>"
    }
    return "<w:p><w:pPr>$borderXml<w:spacing w:before=`"$SpaceBefore`" w:after=`"$SpaceAfter`" w:line=`"$Line`" w:lineRule=`"auto`"/>$indXml<w:jc w:val=`"$Align`"/></w:pPr>$RunsXml</w:p>"
}

function New-HeadingXml {
    param(
        [string]$Text,
        [int]$Level = 1
    )
    if ($Level -eq 1) {
        $r = New-RunXml -Text $Text -Bold -Color '1F4E79' -SizeHalfPt 30
        return New-ParagraphXml -RunsXml $r -SpaceBefore 180 -SpaceAfter 120 -BottomBorderColor '1F4E79'
    }
    elseif ($Level -eq 2) {
        $r = New-RunXml -Text $Text -Bold -Color '1F4E79' -SizeHalfPt 25
        return New-ParagraphXml -RunsXml $r -SpaceBefore 200 -SpaceAfter 100 -BottomBorderColor 'D9E2F3'
    }
    else {
        $r = New-RunXml -Text $Text -Bold -Color '2F5597' -SizeHalfPt 22
        return New-ParagraphXml -RunsXml $r -SpaceBefore 120 -SpaceAfter 80
    }
}

function New-CoverTableRowXml {
    param(
        [string]$Label,
        [string]$Value,
        [switch]$HighlightPlaceholder
    )
    $labelRun = New-RunXml -Text $Label -Bold -Color '1F4E79' -SizeHalfPt 21
    $valColor = if ($HighlightPlaceholder) { '9A3412' } else { '1F2937' }
    $valRun = if ($HighlightPlaceholder) {
        New-RunXml -Text $Value -Bold -Color $valColor -SizeHalfPt 21
    } else {
        New-RunXml -Text $Value -Color $valColor -SizeHalfPt 21
    }
    $labelPara = New-ParagraphXml -RunsXml $labelRun -SpaceBefore 40 -SpaceAfter 40 -Line 240
    $valPara = New-ParagraphXml -RunsXml $valRun -SpaceBefore 40 -SpaceAfter 40 -Line 240

    return @"
<w:tr>
  <w:tc>
    <w:tcPr>
      <w:tcW w:w="3200" w:type="dxa"/>
      <w:shd w:val="clear" w:color="auto" w:fill="D9E2F3"/>
      <w:tcMar><w:top w:w="90" w:type="dxa"/><w:bottom w:w="90" w:type="dxa"/><w:left w:w="140" w:type="dxa"/><w:right w:w="140" w:type="dxa"/></w:tcMar>
      <w:vAlign w:val="center"/>
    </w:tcPr>
    $labelPara
  </w:tc>
  <w:tc>
    <w:tcPr>
      <w:tcW w:w="6160" w:type="dxa"/>
      <w:shd w:val="clear" w:color="auto" w:fill="FFFFFF"/>
      <w:tcMar><w:top w:w="90" w:type="dxa"/><w:bottom w:w="90" w:type="dxa"/><w:left w:w="140" w:type="dxa"/><w:right w:w="140" w:type="dxa"/></w:tcMar>
      <w:vAlign w:val="center"/>
    </w:tcPr>
    $valPara
  </w:tc>
</w:tr>
"@
}

function New-BodyParagraph {
    param([string]$Text)
    $r = New-RunXml -Text $Text -Color '1F2937' -SizeHalfPt 22
    return New-ParagraphXml -RunsXml $r -Align 'both' -SpaceBefore 0 -SpaceAfter 140 -Line 276
}

function New-PlaceholderParagraph {
    param([string]$Text)
    $r = New-RunXml -Text $Text -Italic -Color '6B7280' -SizeHalfPt 21
    return New-ParagraphXml -RunsXml $r -Align 'left' -SpaceBefore 40 -SpaceAfter 140 -Line 260
}

function New-ReferenceParagraph {
    param([string]$RunsXml)
    return New-ParagraphXml -RunsXml $RunsXml -Align 'left' -SpaceBefore 20 -SpaceAfter 100 -Line 252 -IndentLeft 420 -Hanging 420
}

# --- Build Cover Page ---
$coverBanner = @"
<w:tbl>
  <w:tblPr>
    <w:tblW w:w="9360" w:type="dxa"/>
    <w:tblBorders>
      <w:top w:val="none"/><w:left w:val="none"/><w:bottom w:val="none"/><w:right w:val="none"/>
      <w:insideH w:val="none"/><w:insideV w:val="none"/>
    </w:tblBorders>
  </w:tblPr>
  <w:tr>
    <w:tc>
      <w:tcPr>
        <w:tcW w:w="9360" w:type="dxa"/>
        <w:shd w:val="clear" w:color="auto" w:fill="1F4E79"/>
        <w:tcMar><w:top w:w="180" w:type="dxa"/><w:bottom w:w="180" w:type="dxa"/><w:left w:w="200" w:type="dxa"/><w:right w:w="200" w:type="dxa"/></w:tcMar>
      </w:tcPr>
      $(New-ParagraphXml -RunsXml (New-RunXml -Text 'CCT College Dublin' -Bold -Color 'FFFFFF' -SizeHalfPt 36) -Align 'center' -SpaceBefore 0 -SpaceAfter 60 -Line 240)
      $(New-ParagraphXml -RunsXml (New-RunXml -Text 'Continuous Assessment Cover Sheet' -Bold -Color 'D9E2F3' -SizeHalfPt 26) -Align 'center' -SpaceBefore 0 -SpaceAfter 0 -Line 240)
    </w:tc>
  </w:tr>
</w:tbl>
"@

$coverSpacer = New-ParagraphXml -RunsXml (New-RunXml -Text '' -SizeHalfPt 16) -SpaceBefore 0 -SpaceAfter 120

$coverRows = @(
    (New-CoverTableRowXml -Label 'Programme Title' -Value 'BSc (Hons) in Computing in IT (3rd Yr)'),
    (New-CoverTableRowXml -Label 'Delivery Mode' -Value 'FT'),
    (New-CoverTableRowXml -Label 'Cohort Details' -Value 'BSc (Hons) in Computing in IT - Sept 2024 cohort, Semester 5'),
    (New-CoverTableRowXml -Label 'Module Title' -Value 'Distributed Digital Transactions'),
    (New-CoverTableRowXml -Label 'Assignment Title & Type' -Value 'CA2 (Individual — 40% Weighting)'),
    (New-CoverTableRowXml -Label 'Lecturer' -Value 'Dr. Muhammad Iqbal'),
    (New-CoverTableRowXml -Label 'Student Name' -Value 'Caio Cesar Santos Mendes De Carvalho'),
    (New-CoverTableRowXml -Label 'Student Number' -Value '2024285'),
    (New-CoverTableRowXml -Label 'Submission Deadline' -Value 'Sunday 13th December 2026 @ 11:59pm'),
    (New-CoverTableRowXml -Label 'Consultancy Scenario' -Value 'Robust Blockchain Solutions for UrbanMove Taxi Services (Ireland)'),
    (New-CoverTableRowXml -Label 'GitHub Repository Link' -Value '[INSERT GITHUB REPOSITORY LINK HERE]' -HighlightPlaceholder),
    (New-CoverTableRowXml -Label 'Word Count (Body Text Only)' -Value '[To be finalised in Part 4 — Max 700 words]' -HighlightPlaceholder)
) -join "`n"

$coverTable = @"
<w:tbl>
  <w:tblPr>
    <w:tblW w:w="9360" w:type="dxa"/>
    <w:tblBorders>
      <w:top w:val="single" w:sz="6" w:space="0" w:color="8EA9DB"/>
      <w:left w:val="single" w:sz="6" w:space="0" w:color="8EA9DB"/>
      <w:bottom w:val="single" w:sz="6" w:space="0" w:color="8EA9DB"/>
      <w:right w:val="single" w:sz="6" w:space="0" w:color="8EA9DB"/>
      <w:insideH w:val="single" w:sz="4" w:space="0" w:color="B4C6E7"/>
      <w:insideV w:val="single" w:sz="4" w:space="0" w:color="B4C6E7"/>
    </w:tblBorders>
  </w:tblPr>
  <w:tblGrid><w:gridCol w:w="3200"/><w:gridCol w:w="6160"/></w:tblGrid>
  $coverRows
</w:tbl>
"@

$declarationNote = New-ParagraphXml -RunsXml (
    (New-RunXml -Text 'Academic Integrity Statement: ' -Bold -Color '1F4E79' -SizeHalfPt 20) +
    (New-RunXml -Text 'I confirm that this submission is my own work, adheres to CCT College Dublin academic integrity policies, and accurately declares all permitted GenAI support in Appendices A and B.' -Color '374151' -SizeHalfPt 20)
) -Align 'both' -SpaceBefore 220 -SpaceAfter 80 -Line 250

$pageBreak = '<w:p><w:r><w:br w:type="page"/></w:r></w:p>'

# --- Build Report Body ---
$mainTitle = New-HeadingXml -Text 'Blockchain Adoption Proposal for UrbanMove Taxi Services' -Level 1

$q1Heading = New-HeadingXml -Text 'Question 1: Blockchain Purpose, Applications, and Implications in Taxi Services (30 Marks)' -Level 2

$q1Para1Text = 'Blockchain is a decentralised, cryptographically linked ledger replicated across peer-to-peer nodes, enabling tamper-evident records and trustless value exchange without central intermediaries (Bashir, 2020). For UrbanMove Taxi Services, blockchain can transform passenger booking, driver credential verification, journey logging, and automated fare settlement via smart contracts (Baza et al., 2021). Unlike traditional centralised taxi systems—where proprietary booking apps, passenger databases, payment gateways, driver registries, and GPS tracking platforms create single points of failure, intermediary fees, and opaque dispute handling—a permissioned blockchain offers shared verifiability, cryptographic auditability, and automated escrow settlement. However, key limitations include throughput scalability, transaction (gas) costs, key-management complexity, and on-chain storage constraints.'

$q1Para2Text = 'Integrating blockchain into UrbanMove raises critical social, ethical, and legal considerations. Socially and ethically, verifiable driver licensing and transparent fare settlement strengthen passenger trust, reduce billing disputes, and lower platform commissions, though digital-wallet barriers could risk excluding non-technical or cash-reliant passengers. Conversely, public ledger transparency directly conflicts with passenger privacy: taxi operations generate highly sensitive personal and continuous GPS location data that can reveal home addresses and daily routines (Baza et al., 2021). Legally, blockchain immutability creates tension with the EU General Data Protection Regulation (GDPR) and the Irish Data Protection Act 2018—specifically data minimisation (Article 5), rectification (Article 16), and the right to erasure (Article 17)—while decentralised governance blurs data-controller accountability (Finck, 2019). Furthermore, UrbanMove must satisfy Ireland''s Taxi Regulation Act 2013 and National Transport Authority (NTA) Small Public Service Vehicle (SPSV) licensing, fare, and record-keeping rules. Consequently, UrbanMove should adopt a hybrid permissioned architecture storing encrypted personal and location data off-chain, recording only cryptographic hashes and pseudonymous identifiers on-chain to balance data security, auditability, and statutory compliance.'

$q1Para1 = New-BodyParagraph -Text $q1Para1Text
$q1Para2 = New-BodyParagraph -Text $q1Para2Text

$q2Heading = New-HeadingXml -Text 'Question 2: Smart Contract Design Principles, Solidity Prototype, and Execution (50 Marks)' -Level 2
$q2Placeholder = New-PlaceholderParagraph -Text '[To be completed in Part 2: Four Smart Contract Design Principles (DP-1 to DP-4), UrbanMoveTaxi.sol Solidity prototype, discussion of immutability/transparency/decentralisation, and Remix IDE execution screenshots.]'

$q3Heading = New-HeadingXml -Text 'Question 3: Regulatory, Ethical, Security, and Passenger Satisfaction Framework (20 Marks)' -Level 2
$q3Placeholder = New-PlaceholderParagraph -Text '[To be completed in Part 3: Student-created flowchart/diagram addressing passenger privacy, data security, journey/payment integrity, and GDPR/Irish Data Protection Act 2018/NTA compliance, plus component discussion.]'

$refHeading = New-HeadingXml -Text 'References (Harvard Style)' -Level 2

$refsXml = @(
    (New-ReferenceParagraph -RunsXml (
        (New-RunXml -Text 'Bashir, I. (2020) ' -SizeHalfPt 20) +
        (New-RunXml -Text 'Mastering Blockchain' -Italic -SizeHalfPt 20) +
        (New-RunXml -Text '. 3rd edn. Birmingham: Packt Publishing.' -SizeHalfPt 20)
    )),
    (New-ReferenceParagraph -RunsXml (
        (New-RunXml -Text 'Baza, M., Lasla, N., Mahmoud, M.M.E.A., Srivastava, G. and Abdallah, M. (2021) ''B-Ride: Ride Sharing With Privacy-Preservation, Trust and Fair Payment Atop Public Blockchain'', ' -SizeHalfPt 20) +
        (New-RunXml -Text 'IEEE Transactions on Network Science and Engineering' -Italic -SizeHalfPt 20) +
        (New-RunXml -Text ', 8(2), pp. 1214–1229. doi:10.1109/TNSE.2019.2959230.' -SizeHalfPt 20)
    )),
    (New-ReferenceParagraph -RunsXml (
        (New-RunXml -Text 'Data Protection Act 2018' -Italic -SizeHalfPt 20) +
        (New-RunXml -Text ' (Ireland), No. 7 of 2018.' -SizeHalfPt 20)
    )),
    (New-ReferenceParagraph -RunsXml (
        (New-RunXml -Text 'Finck, M. (2019) ' -SizeHalfPt 20) +
        (New-RunXml -Text 'Blockchain and the General Data Protection Regulation: Can distributed ledgers be squared with European data protection law?' -Italic -SizeHalfPt 20) +
        (New-RunXml -Text ' Brussels: European Parliament, Panel for the Future of Science and Technology (STOA). Available at: https://www.europarl.europa.eu/stoa/en/document/EPRS_STU(2019)634445 (Accessed: 7 December 2026).' -SizeHalfPt 20)
    )),
    (New-ReferenceParagraph -RunsXml (
        (New-RunXml -Text 'Regulation (EU) 2016/679 of the European Parliament and of the Council of 27 April 2016 (General Data Protection Regulation – GDPR).' -SizeHalfPt 20)
    )),
    (New-ReferenceParagraph -RunsXml (
        (New-RunXml -Text 'Taxi Regulation Act 2013' -Italic -SizeHalfPt 20) +
        (New-RunXml -Text ' (Ireland), No. 37 of 2013 (National Transport Authority – SPSV Regulatory Framework).' -SizeHalfPt 20)
    ))
) -join "`n"

$appHeading = New-HeadingXml -Text 'Appendices: AI Fluency Framework Declaration' -Level 2
$appPlaceholder = New-PlaceholderParagraph -Text '[To be completed in Part 4: Delegation, Description, Discernment (~100 words), Diligence (~100 words), Appendix A (GenAI Tools Declaration), and Appendix B (Exact Prompts Used).]'

$documentXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
            xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <w:body>
    $coverBanner
    $coverSpacer
    $coverTable
    $declarationNote
    $pageBreak
    $mainTitle
    $q1Heading
    $q1Para1
    $q1Para2
    $q2Heading
    $q2Placeholder
    $q3Heading
    $q3Placeholder
    $refHeading
    $refsXml
    $appHeading
    $appPlaceholder
    <w:sectPr>
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="708" w:footer="708" w:gutter="0"/>
    </w:sectPr>
  </w:body>
</w:document>
"@

$contentTypesXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>
"@

$relsXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>
"@

$docRelsXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
</Relationships>
"@

if (Test-Path $outputDocx) {
    Remove-Item $outputDocx -Force
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$fs = New-Object System.IO.FileStream($outputDocx, [System.IO.FileMode]::Create)
$archive = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create)

function Add-ZipEntryText {
    param(
        [System.IO.Compression.ZipArchive]$Zip,
        [string]$EntryPath,
        [string]$Content
    )
    $entry = $Zip.CreateEntry($EntryPath)
    $writer = New-Object System.IO.StreamWriter($entry.Open(), $utf8NoBom)
    $writer.Write($Content)
    $writer.Close()
}

try {
    Add-ZipEntryText -Zip $archive -EntryPath '[Content_Types].xml' -Content $contentTypesXml
    Add-ZipEntryText -Zip $archive -EntryPath '_rels/.rels' -Content $relsXml
    Add-ZipEntryText -Zip $archive -EntryPath 'word/document.xml' -Content $documentXml
    Add-ZipEntryText -Zip $archive -EntryPath 'word/_rels/document.xml.rels' -Content $docRelsXml
}
finally {
    $archive.Dispose()
    $fs.Dispose()
}

Write-Output "Generated: $outputDocx"

