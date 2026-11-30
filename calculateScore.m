% Author: Hans And Matthew


function [pointsEarned,correctCount] = calculateScore( ...
    playerAnswers,correctAnswers)

% calculateScore
% Awards 10 points for each correct punctuation mark.

pointsPerAnswer = 10;
pointsEarned = 0;
correctCount = 0;
playerAnswers = {
    'how are you?'
    }
correctAnswers = {
    'how are you?'
    }

for i = 1:length(correctAnswers)

    if playerAnswers(i) == string(correctAnswers{i})

        correctCount = correctCount + 1;
        pointsEarned = pointsEarned + pointsPerAnswer;



    end

    %disp(correctCount)
    %disp(pointsEarned) -- Test purposes

end


end
