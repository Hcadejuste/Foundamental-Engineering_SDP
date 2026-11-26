
%removePunctuation Take an input sentence and returns a version of it with
%commas removed.
%   Project 5
%   Author: Matt Mitroi
%   Course: ENGR 1181

function improperSentence = removePunctuation(sampleSentence)
% removePunctuation
% Replace punctuation marks with clickable underscores.
% Preserve ordinary spaces between words.

improperSentence = char(sampleSentence);

punctuationMarks = [',.!?;:''"-()'];

for i = 1:length(sampleSentence)
    if ismember(sampleSentence(i),punctuationMarks)
        improperSentence(i) = '_';
    end
end

end