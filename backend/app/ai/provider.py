import json
from abc import ABC, abstractmethod
from typing import Dict, List, Any, Optional
from dataclasses import dataclass, field

@dataclass
class AIResponse:
    content: str
    model: str
    tokens_used: int
    sources: List[str]
    # Each call: {"id": str, "name": str, "arguments": dict}
    tool_calls: List[Dict[str, Any]] = field(default_factory=list)


def _parse_tool_calls(message) -> List[Dict[str, Any]]:
    """Turn OpenAI tool calls into plain dicts with decoded arguments."""
    calls = []
    for call in getattr(message, "tool_calls", None) or []:
        try:
            arguments = json.loads(call.function.arguments or "{}")
        except json.JSONDecodeError:
            arguments = {}
        calls.append({"id": call.id, "name": call.function.name, "arguments": arguments})
    return calls

class AIProvider(ABC):
    @abstractmethod
    async def chat(
        self,
        messages: List[Dict[str, Any]],
        model: Optional[str] = None,
        tools: Optional[List[Dict]] = None,
        json_output: bool = False,
    ) -> AIResponse:
        """Send messages. With tools, the reply may contain tool_calls.
        With json_output, the model must answer with one JSON object."""
    
    @abstractmethod
    async def structured_output(self, messages: List[Dict[str, str]], schema: Dict, model: Optional[str] = None) -> Dict:
        pass

class OpenAIProvider(AIProvider):
    def __init__(self, api_key: str):
        import openai
        self.client = openai.AsyncOpenAI(api_key=api_key)
    
    async def chat(
        self,
        messages: List[Dict[str, Any]],
        model: Optional[str] = None,
        tools: Optional[List[Dict]] = None,
        json_output: bool = False,
    ) -> AIResponse:
        from app.config import settings
        kwargs: Dict[str, Any] = {}
        if tools:
            kwargs["tools"] = tools
        if json_output:
            kwargs["response_format"] = {"type": "json_object"}
        response = await self.client.chat.completions.create(
            model=model or settings.OPENAI_MODEL,
            messages=messages,
            # Widget data should be factual and repeatable
            temperature=0.2 if json_output else 0.7,
            timeout=60,
            **kwargs,
        )
        message = response.choices[0].message
        return AIResponse(
            content=message.content or "",
            model=response.model,
            tokens_used=getattr(response.usage, 'total_tokens', 0) or 0,
            sources=[],
            tool_calls=_parse_tool_calls(message),
        )
    
    async def structured_output(self, messages: List[Dict[str, str]], schema: Dict, model: Optional[str] = None) -> Dict:
        from app.config import settings
        response = await self.client.chat.completions.create(
            model=model or settings.OPENAI_MODEL,
            messages=messages,
            response_format={"type": "json_object"},
            timeout=60,
        )
        content = response.choices[0].message.content or "{}"
        try:
            return json.loads(content)
        except json.JSONDecodeError:
            return {"error": "invalid_json", "raw": content}

def get_provider() -> AIProvider:
    from app.config import settings
    if settings.OPENAI_API_KEY:
        return OpenAIProvider(settings.OPENAI_API_KEY)
    else:
        return MockProvider()

class MockProvider(AIProvider):
    async def chat(
        self,
        messages: List[Dict[str, Any]],
        model: Optional[str] = None,
        tools: Optional[List[Dict]] = None,
        json_output: bool = False,
    ) -> AIResponse:
        return AIResponse(
            content="Mock AI response",
            model="mock",
            tokens_used=10,
            sources=[]
        )
    
    async def structured_output(self, messages: List[Dict[str, str]], schema: Dict, model: Optional[str] = None) -> Dict:
        return {"status": "ok", "mock": True}