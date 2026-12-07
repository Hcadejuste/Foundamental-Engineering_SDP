% Author: Hans and Matthew. 
 %Course: ENGR 1181

function [sentence,answers,explanations] = generateSentence(difficulty)

% generateSentence
% Randomly selects a question based on difficulty.
% Each underscore represents one missing punctuation mark.

switch string(difficulty)

    case "easy"

        questions = {
            'how are you_'
            'the dog is sleeping_'
            'watch out_'
            'where is my book_'
            'what a beautiful day_'
            'i love reading_'
        };

        solutions = {
            {'?'}
            {'.'}
            {'!'}
            {'?'}
            {'!'}
            {'.'}
        };

        explanationsList = {
            {'a question mark ends a direct question'}
            {'a period ends a statement'}
            {'an exclamation mark expresses a warning'}
            {'a question mark ends a direct question'}
            {'an exclamation mark shows strong emotion'}
            {'a period ends a statement'}
        };

    case "medium"

        questions = {
            'after lunch_ we went home.'
            'i was tired_ but i kept working.'
            'bring these items_ paper and pens.'
            'i studied hard_ i passed the test.'
            'she said_ hello.'
        };

        solutions = {
            {','}
            {','}
            {':'}
            {';'}
            {','}
        };

        explanationsList = {
            {'a comma follows an introductory phrase'}
            {'a comma joins clauses connected by but'}
            {'a colon introduces a list'}
            {'a semicolon connects related independent clauses'}
            {'a comma can introduce direct speech'}
        };

    case "difficult"

        questions = {
            'i studied hard_ however_ i failed.'
            'he said_ _i will return._'
            'the students_ projects were excellent.'
            'the storm ended_ the roads were wet.'
            'my brother_ who lives here_ is a doctor.'
            'she had one goal_ to succeed.'
        };

        solutions = {
            {';',','}
            {',','"','"'}
            {''''}
            {';'}
            {',',','}
            {':'}
        };

        explanationsList = {
            {'a semicolon joins independent clauses', ...
             'a comma follows however'}
            {'a comma introduces direct speech', ...
             'quotation marks open direct speech', ...
             'quotation marks close direct speech'}
            {'an apostrophe marks plural possession'}
            {'a semicolon joins related independent clauses'}
            {'a comma opens a nonessential clause', ...
             'a comma closes a nonessential clause'}
            {'a colon introduces an explanation'}
        };

    otherwise
        error('Invalid difficulty level.');
end

% Randomly select a question
index = randi(length(questions));

sentence = questions{index};
answers = solutions{index};
explanations = explanationsList{index};

end
