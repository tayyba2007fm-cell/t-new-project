import React from 'react';
import { render } from '@testing-library/react';
import CreateCV from './CreateCV';

test('inspects CreateCV personal info rendering', () => {
  const { container } = render(<CreateCV />);
  
  const personalInfoSection = container.querySelector('.cv-form-body');
  console.log("=== PERSONAL INFO SECTION DOM ===");
  console.log(personalInfoSection ? personalInfoSection.innerHTML : "Not Found");
});
