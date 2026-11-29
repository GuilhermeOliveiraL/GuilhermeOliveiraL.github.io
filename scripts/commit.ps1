[CmdletBinding(DefaultParameterSetName = 'Staged')]
param (
    [Parameter(Mandatory, Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string]$Message,

    [Parameter(Mandatory, ParameterSetName = 'Selected')]
    [ValidateNotNullOrEmpty()]
    [string[]]$Path,

    [Parameter(Mandatory, ParameterSetName = 'All')]
    [switch]$All
)

$repository = Split-Path -Parent $PSScriptRoot
$git = @('-C', $repository, '--literal-pathspecs')
$branch = git @git symbolic-ref --quiet --short HEAD
if ($LASTEXITCODE -ne 0) {
    throw 'Switch to a local branch before committing and pushing.'
}

git @git fetch origin
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$remoteBranch = "refs/remotes/origin/$branch"
git @git show-ref --verify --quiet $remoteBranch
if ($LASTEXITCODE -eq 0) {
    git @git merge-base --is-ancestor $remoteBranch HEAD
    if ($LASTEXITCODE -ne 0) {
        throw "origin/$branch has commits missing locally. Review with git status and git log HEAD..origin/$branch before syncing. No commit was created."
    }
}

$commitArgs = @('commit', '-m', $Message)

if ($Path) {
    git @git add -- @Path
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    $commitArgs += @('--only', '--') + $Path
}
elseif ($All) {
    git @git add --all
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

git @git @commitArgs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

git @git push --set-upstream origin "HEAD:refs/heads/$branch"
if ($LASTEXITCODE -ne 0) {
    Write-Warning "The commit is saved locally. After fixing the push error, retry with git push origin HEAD."
    exit $LASTEXITCODE
}
