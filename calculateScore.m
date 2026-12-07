% Author: Hans 
% Course: ENGR 1181
% calculateScore
% Awards 10 points for each correct punctuation mark.

function [pointsEarned,correctCount] = calculateScore( ...
    playerAnswers,correctAnswers)



pointsPerAnswer = 10;
pointsEarned = 0;
correctCount = 0;

   
for i = 1:length(correctAnswers)

    if playerAnswers(i) == string(correctAnswers{i})

        correctCount = correctCount + 1;
        pointsEarned = pointsEarned + pointsPerAnswer;
       
    end
end





    




