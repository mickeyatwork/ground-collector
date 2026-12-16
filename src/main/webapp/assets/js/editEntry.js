/**
 * New Entry page scripts for searchable dropdown functionality
 */
document.addEventListener('DOMContentLoaded', function() {
    // Initialize select2 for team dropdowns
    $('#homeTeamId').select2({
        placeholder: "--Select Option--",
        width: '100%',
        templateResult: formatTeam
    });

    $('#awayTeamId').select2({
        placeholder: "--Select Option--",
        width: '100%',
        templateResult: formatTeam
    });

    // Initialize select2 for venue and competition dropdowns
    $('#groundId').select2({
        placeholder: "--Select Option--",
        width: '100%'
    });

    $('#competitionId').select2({
        placeholder: "--Select Option--",
        width: '100%'
    });

    // Function to format teams in dropdown with logos
    function formatTeam(team) {
        if (!team.id) {
            return team.text;
        }

        var imgSrc = $(team.element).data('img');
        if(!imgSrc) {
            return team.text;
        }

        var $team = $(
            '<span><img src="' + imgSrc + '" height="20px" width="20px" style="margin-right: 10px;" /> ' + team.text + '</span>'
        );

        return $team;
    }

    // Show initial badges for the currently selected teams
    var initialHomeImg = $('#homeTeamId').find('option:selected').data('img');
    if (initialHomeImg) {
        $('#homeBadge').attr('src', initialHomeImg);
    }
    var initialAwayImg = $('#awayTeamId').find('option:selected').data('img');
    if (initialAwayImg) {
        $('#awayBadge').attr('src', initialAwayImg);
    }

    // Update the badge when selection changes
    $('#homeTeamId').on('change', function() {
        var imgSrc = $(this).find('option:selected').data('img');
        $('#homeBadge').attr('src', imgSrc || '');
    });

    $('#awayTeamId').on('change', function() {
        var imgSrc = $(this).find('option:selected').data('img');
        $('#awayBadge').attr('src', imgSrc || '');
    });
});
