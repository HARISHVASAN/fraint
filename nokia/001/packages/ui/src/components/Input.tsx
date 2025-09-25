import React from 'react';
import { Input as TamaguiInput, styled, InputProps as TamaguiInputProps } from '@tamagui/core';
import { Text } from '@tamagui/core';

export interface InputProps extends TamaguiInputProps {
  label?: string;
  error?: string;
  helperText?: string;
  required?: boolean;
  leftIcon?: React.ReactNode;
  rightIcon?: React.ReactNode;
}

const StyledInput = styled(TamaguiInput, {
  name: 'Input',
  backgroundColor: '$background',
  borderWidth: 1,
  borderColor: '$border',
  borderRadius: '$md',
  paddingHorizontal: '$md',
  paddingVertical: '$sm',
  fontSize: '$md',
  color: '$foreground',
  placeholderTextColor: '$mutedForeground',
  focusStyle: {
    borderColor: '$primary',
    outlineWidth: 0,
  },
  disabledStyle: {
    opacity: 0.5,
    backgroundColor: '$muted',
  },
  errorStyle: {
    borderColor: '$destructive',
  },
});

const Label = styled(Text, {
  fontSize: '$sm',
  fontWeight: '500',
  color: '$foreground',
  marginBottom: '$xs',
});

const ErrorText = styled(Text, {
  fontSize: '$xs',
  color: '$destructive',
  marginTop: '$xs',
});

const HelperText = styled(Text, {
  fontSize: '$xs',
  color: '$mutedForeground',
  marginTop: '$xs',
});

const InputContainer = styled(TamaguiInput, {
  flexDirection: 'column',
  width: '100%',
});

const IconContainer = styled(TamaguiInput, {
  position: 'absolute',
  left: '$md',
  top: '50%',
  transform: [{ translateY: -10 }],
  zIndex: 1,
});

export const Input: React.FC<InputProps> = ({
  label,
  error,
  helperText,
  required = false,
  leftIcon,
  rightIcon,
  ...props
}) => {
  return (
    <InputContainer>
      {label && (
        <Label>
          {label}
          {required && <Text color="$destructive"> *</Text>}
        </Label>
      )}
      <StyledInput
        error={!!error}
        paddingLeft={leftIcon ? '$xl' : '$md'}
        paddingRight={rightIcon ? '$xl' : '$md'}
        {...props}
      />
      {leftIcon && <IconContainer>{leftIcon}</IconContainer>}
      {rightIcon && (
        <IconContainer style={{ left: 'auto', right: '$md' }}>
          {rightIcon}
        </IconContainer>
      )}
      {error && <ErrorText>{error}</ErrorText>}
      {helperText && !error && <HelperText>{helperText}</HelperText>}
    </InputContainer>
  );
};

